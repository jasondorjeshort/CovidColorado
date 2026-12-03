# SPDX-License-Identifier: GPL-3.0-or-later

<#
.SYNOPSIS
  Prints the review queue of .claude/skills/review-oldest-file/SKILL.md: the
  tracked source files whose last review is most out of date, head first.

.DESCRIPTION
  That skill, under Select the file, is this script's contract: what the
  queue orders on and why, what each column and warning means, and what a
  pass does with them.

  The output is read as text by the coordinator choosing a pass, so its
  shape is part of that contract: one object per candidate, the first -Count
  rows of the queue in order (or the one row for -Path); then one summary
  line, which splits the queue by why each file is in it, or says it is
  empty; then any warnings, on the warning stream.

  The ledger read is the reviewed.txt in this script's own skill directory,
  and the history walked is the repository the current directory is in. The
  script throws when git fails, when a line of the ledger or of git's output
  does not parse, or when -Path names no tracked source file with a commit,
  and otherwise prints the queue whatever it holds. It changes nothing.
#>
[CmdletBinding()]
param(
    <#
      A repository-relative path to report instead of the queue head: the
      row for that file, with its rank in the queue, or Rank 0 when it is up
      to date. A path outside the source set below is refused.
    #>
    [Parameter(Position = 0)]
    [string] $Path,

    <#
      How many rows to print from the head of the queue. The summary line
      counts the whole queue whatever this is.
    #>
    [ValidateRange(1, 1000)]
    [int] $Count = 10
)

$ErrorActionPreference = 'Stop'

<#
  What the queue reviews: hand-written source the program or its build reads,
  whatever language it is in. Today that is the Java and the Gradle build
  file; the script extensions are listed so a script added outside the
  excluded trees joins the queue without an edit here.

  Out: the practice's own files under .claude/ (this script included) and
  everything under docs/, which have their own review; the Gradle wrapper,
  which is generated (gradlew and gradlew.bat match no pattern, and the
  wrapper directory holds a jar and a properties file); Eclipse metadata,
  licence files and data resources, which match no pattern. Excluding by
  pathspec rather than by filtering afterwards keeps one set governing both
  the enumeration and the history walk, so the two cannot drift apart.
#>
$sourcePathSpecs = @(
    '*.java'
    '*.gradle'
    '*.kts'
    '*.ps1'
    '*.sh'
    '*.js'
    '*.py'
    ':(exclude).claude'
    ':(exclude)docs'
    ':(exclude)gradle'
)

$repositoryRoot = git rev-parse --show-toplevel
if ($LASTEXITCODE -ne 0) {
    throw 'Run this script inside a Git repository.'
}

Push-Location $repositoryRoot
try {
    $sourcePaths = @(git ls-files -- $sourcePathSpecs)
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not enumerate tracked source files.'
    }

    $currentPaths = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::Ordinal
    )
    foreach ($sourcePath in $sourcePaths) {
        [void] $currentPaths.Add($sourcePath)
    }

    if ($Path) {
        $Path = $Path.Replace('\', '/')
        if ($Path.StartsWith('./', [System.StringComparison]::Ordinal)) {
            $Path = $Path.Substring(2)
        }
        if (-not $currentPaths.Contains($Path)) {
            throw "Not a tracked source file in the review set: $Path"
        }
    }

    <#
      Read the review ledger through git blame, so each line carries the
      committer timestamp of the commit that wrote it. That instant is when
      the review happened: the ISO date on the line is a day in someone's
      timezone and is kept only as history, while the blame epoch is what
      commits are compared against. A pass records its review by appending a
      line, so a path may appear more than once and the latest line wins.

      Blame follows the ledger across a whole-file rename, so the lines moved
      here from an earlier ledger keep the commits that wrote them. It does
      not follow a line moved within the file, which is why a committed line
      is never moved or rewritten.

      A line not yet committed blames to the null commit with the current
      time, so a pass that wrote its line and died before committing has
      still retired its file for now. The status check at the end says so.
    #>
    $ledgerPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'reviewed.txt'
    $reviewed = [System.Collections.Generic.Dictionary[string, int64]]::new(
        [System.StringComparer]::Ordinal
    )
    $reviewedDay = [System.Collections.Generic.Dictionary[string, string]]::new(
        [System.StringComparer]::Ordinal
    )
    $staleLedger = @()
    $entriesByCommit = [System.Collections.Generic.Dictionary[string, int]]::new(
        [System.StringComparer]::Ordinal
    )
    if (Test-Path -LiteralPath $ledgerPath) {
        $blame = git blame --line-porcelain -- $ledgerPath
        if ($LASTEXITCODE -ne 0) {
            throw 'Could not blame reviewed.txt.'
        }

        $lineNumber = 0
        $lineEpoch = [int64] 0
        $lineCommit = $null
        foreach ($line in $blame) {
            if ($line -cmatch '^[0-9a-f]{40} ') {
                $lineCommit = $line.Substring(0, 40)
                continue
            }
            if ($line.StartsWith('committer-time ', [System.StringComparison]::Ordinal)) {
                $lineEpoch = [int64] $line.Substring(15)
                continue
            }
            if (-not $line.StartsWith("`t", [System.StringComparison]::Ordinal)) {
                continue
            }

            $lineNumber++
            $trimmed = $line.Substring(1).Trim()
            if (-not $trimmed -or
                $trimmed.StartsWith('#', [System.StringComparison]::Ordinal)) {
                continue
            }

            $fields = $trimmed.Split(' ', 2)
            if ($fields.Count -ne 2) {
                throw "Could not parse reviewed.txt line ${lineNumber}: $trimmed"
            }

            <#
              The date orders nothing: the blame epoch does. It is what the
              Reviewed column prints, so the column says what the ledger line
              says. The parse is a format check, so a malformed date is still
              an error rather than a line that silently means nothing.
            #>
            $reviewDate = [datetime]::MinValue
            $parsed = [datetime]::TryParseExact(
                $fields[0], 'yyyy-MM-dd', [cultureinfo]::InvariantCulture,
                [System.Globalization.DateTimeStyles]::None, [ref] $reviewDate)
            if (-not $parsed) {
                throw "Could not parse reviewed.txt date on line ${lineNumber}: $trimmed"
            }

            if ($entriesByCommit.ContainsKey($lineCommit)) {
                $entriesByCommit[$lineCommit]++
            } else {
                $entriesByCommit[$lineCommit] = 1
            }

            $reviewedPath = $fields[1].Trim()
            if (-not $currentPaths.Contains($reviewedPath)) {
                $staleLedger += "$reviewedPath (line ${lineNumber}, not a tracked source path)"
                continue
            }

            if (-not $reviewed.ContainsKey($reviewedPath) -or
                $lineEpoch -gt $reviewed[$reviewedPath]) {
                $reviewed[$reviewedPath] = $lineEpoch
                $reviewedDay[$reviewedPath] = $fields[0]
            }
        }
    }

    <#
      One pass over source history collects, per current path, its latest
      touch, the lines added and deleted after its review, and the commits
      that did it. The review commit itself touches the reviewed file when
      the pass changed it, and shares the ledger line's epoch, so the strict
      comparison leaves it out.

      --no-renames because with detection on, numstat prints a renamed path
      as "old => new", which matches no tracked path and would drop the
      commit silently; off, the rename arrives as an add of the new path
      carrying every line, which is what an unreviewed file's lines are.

      The table is keyed by path as git spells it. A PowerShell hashtable
      ignores case, and two tracked paths differing only in case would share
      one entry.
    #>
    $touches = [System.Collections.Generic.Dictionary[string, object]]::new(
        [System.StringComparer]::Ordinal
    )
    $currentCommit = $null
    $currentEpoch = [int64] 0
    $currentDate = $null
    $currentSubject = $null

    $history = git log '--format=@@@%H%x09%ct%x09%cs%x09%s' --numstat --no-renames `
        --diff-filter=ACMRT -- $sourcePathSpecs
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not read source file history.'
    }

    foreach ($line in $history) {
        if ($line.StartsWith('@@@', [System.StringComparison]::Ordinal)) {
            $parts = $line.Substring(3).Split("`t", 4)
            if ($parts.Count -ne 4) {
                throw "Could not parse Git history header: $line"
            }
            $currentCommit = $parts[0]
            $currentEpoch = [int64] $parts[1]
            $currentDate = $parts[2]
            $currentSubject = $parts[3]
            continue
        }

        if (-not $line) {
            continue
        }
        $stat = $line.Split("`t", 3)
        if ($stat.Count -ne 3) {
            throw "Could not parse Git numstat line: $line"
        }
        $touchedPath = $stat[2]
        if (-not $currentPaths.Contains($touchedPath)) {
            continue
        }

        # numstat prints "-" for both counts of a binary pair; such a commit
        # counts as no lines rather than stopping the queue.
        $lines = [int64] 0
        if ($stat[0] -ne '-') {
            $lines = [int64] $stat[0] + [int64] $stat[1]
        }

        if (-not $touches.ContainsKey($touchedPath)) {
            $touches[$touchedPath] = [pscustomobject] @{
                Path = $touchedPath
                Epoch = [int64] 0
                Date = $null
                Commit = $null
                Subject = $null
                Since = [int64] 0
                Commits = [int64] 0
            }
        }
        $touch = $touches[$touchedPath]

        if ($currentEpoch -gt $touch.Epoch) {
            $touch.Epoch = $currentEpoch
            $touch.Date = $currentDate
            $touch.Commit = $currentCommit
            $touch.Subject = $currentSubject
        }

        if (-not $reviewed.ContainsKey($touchedPath) -or
            $currentEpoch -gt $reviewed[$touchedPath]) {
            $touch.Since += $lines
            $touch.Commits++
        }
    }

    if ($Path -and -not $touches.ContainsKey($Path)) {
        throw "Tracked but never committed, so not yet reviewable: $Path"
    }

    <#
      The queue: files by Since, most first. Since is the lines changed since
      anyone read the file as a whole: added plus deleted over every commit
      after the last review, or over every commit ever for a file never
      reviewed. The older last touch breaks ties so the quieter of two equal
      files comes first, and path order after that. A file with no line
      changed since its review is up to date and not a candidate; the next
      commit that changes a line in it puts it back.

      The sort's output is what gets wrapped, not its input: Sort-Object
      decides the shape of what it emits, and a single match left unwrapped
      is a bare PSCustomObject whose .Count is $null rather than 1.
    #>
    $unreviewedCount = 0
    $unsorted = @(
        foreach ($sourcePath in $sourcePaths) {
            if (-not $touches.ContainsKey($sourcePath)) {
                continue
            }
            $touch = $touches[$sourcePath]
            if ($touch.Since -gt 0) {
                if (-not $reviewed.ContainsKey($sourcePath)) {
                    $unreviewedCount++
                }
                $touch
            }
        }
    )
    $remaining = @($unsorted |
        Sort-Object @{ Expression = 'Since'; Descending = $true }, Epoch, Path)

    if ($Path) {
        $rankOf = 0
        for ($i = 0; $i -lt $remaining.Count; $i++) {
            if ($remaining[$i].Path -ceq $Path) {
                $rankOf = $i + 1
                break
            }
        }
        $rows = @([pscustomobject] @{ Rank = $rankOf; Touch = $touches[$Path] })
    } else {
        $rankOf = 0
        $rows = @(
            foreach ($candidate in ($remaining | Select-Object -First $Count)) {
                $rankOf++
                [pscustomobject] @{ Rank = $rankOf; Touch = $candidate }
            }
        )
    }

    foreach ($row in $rows) {
        $candidate = $row.Touch
        $status = @(git status --short -- $candidate.Path)
        if ($LASTEXITCODE -ne 0) {
            throw "Could not read status for $($candidate.Path)."
        }

        $isReviewed = $reviewed.ContainsKey($candidate.Path)
        [pscustomobject] @{
            Rank = $row.Rank
            Since = $candidate.Since
            Commits = $candidate.Commits
            Reviewed = if ($isReviewed) { $reviewedDay[$candidate.Path] } else { 'never' }
            LastTouch = $candidate.Date
            Commit = $candidate.Commit
            Status = if ($status.Count -eq 0) { 'clean' } else { $status -join ' ' }
            Path = $candidate.Path
            Subject = $candidate.Subject
        }
    }

    if ($remaining.Count -eq 0) {
        Write-Output ('Every tracked source file has been reviewed since its last commit. ' +
            'Nothing is in the queue until the next commit to a source file.')
    } else {
        Write-Output ("Queue: $unreviewedCount never reviewed, " +
            "$($remaining.Count - $unreviewedCount) reviewed and committed to since; " +
            "$($touches.Count - $remaining.Count) of $($touches.Count) tracked source files with a commit are up to date.")
    }

    $uncommitted = @($sourcePaths | Where-Object { -not $touches.ContainsKey($_) })
    if ($uncommitted.Count -gt 0) {
        Write-Warning ('Excluded tracked source paths with no commit: ' +
            ($uncommitted -join ', '))
    }

    if ($staleLedger.Count -gt 0) {
        Write-Warning ('Dead reviewed.txt lines, safe to sweep: ' +
            ($staleLedger -join ', '))
    }

    <#
      A pass writes one ledger line per file it reviewed, two at most. More
      entry lines than that blaming to one commit means the ledger was
      rewritten, sorted or re-encoded, and every line it touched now dates
      its review to that commit: those files drop out of the queue silently.
      The null commit (all zeros) is an uncommitted rewrite of the same kind.
    #>
    foreach ($pair in $entriesByCommit.GetEnumerator()) {
        if ($pair.Value -gt 2) {
            Write-Warning ("$($pair.Value) reviewed.txt entries blame to one commit, " +
                "$($pair.Key): the ledger was rewritten and those reviews are re-dated. " +
                'Restore the lines from history before trusting the queue.')
        }
    }

    <#
      The ledger above was blamed from the working tree, so a line written by
      a pass that never committed has already retired its file from the rows
      printed. Nothing else would notice: the file is gone from the queue and
      no commit says it was reviewed. Say so, rather than let the next pass
      start on top of an unfinished one.
    #>
    $ledgerStatus = @(git status --short -- $ledgerPath)
    if ($LASTEXITCODE -ne 0) {
        throw 'Could not read status for reviewed.txt.'
    }
    if ($ledgerStatus.Count -gt 0) {
        Write-Warning ('reviewed.txt has uncommitted changes: a previous pass wrote ' +
            'its line and did not commit. Finish that commit before starting another pass.')
    }
} finally {
    Pop-Location
}
