<#
.SYNOPSIS
    Structural check of skills made from a transcript in a created-skills folder.

.DESCRIPTION
    The folder can also hold skills written by hand, which have no Source
    section and would fail here: pass -Only with the transcript-derived ones.

    Checks what can be checked mechanically: frontmatter, naming, the required
    Source section and references between sibling skills. It cannot judge
    whether a skill is faithful to its transcript; that check is done by reading.

    Exit code 0 when no skill fails, 1 when at least one does, 2 on bad input.

.PARAMETER Path
    The created-skills folder. Defaults to .\created-skills.

.PARAMETER Only
    Check only these skill folders (names). References are still resolved
    against every folder in Path.
#>
param(
    [string]$Path = (Join-Path (Get-Location) 'created-skills'),
    [string[]]$Only
)

if (-not (Test-Path -LiteralPath $Path -PathType Container)) {
    [Console]::Error.WriteLine("check: folder not found: $Path")
    exit 2
}

$all = @(Get-ChildItem -LiteralPath $Path -Directory | Sort-Object Name)
$known = @($all | ForEach-Object { $_.Name })
$dirs = $all
if ($Only) { $dirs = @($all | Where-Object { $Only -contains $_.Name }) }
if ($dirs.Count -eq 0) {
    [Console]::Error.WriteLine("check: no skill folders to check in $Path")
    exit 2
}

$readme = $null
$readmePath = Join-Path $Path 'README.md'
if (Test-Path -LiteralPath $readmePath -PathType Leaf) { $readme = [System.IO.File]::ReadAllText($readmePath) }

$allowedKeys = @('name', 'description', 'license', 'allowed-tools', 'metadata', 'compatibility')
$failed = 0
$warned = 0

foreach ($dir in $dirs) {
    $problems = New-Object System.Collections.Generic.List[string]
    $warnings = New-Object System.Collections.Generic.List[string]
    $file = Join-Path $dir.FullName 'SKILL.md'

    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        $problems.Add('SKILL.md is missing')
    }
    else {
        $text = [System.IO.File]::ReadAllText($file) -replace "`r`n", "`n"
        $m = [regex]::Match($text, '(?s)\A---\n(.*?)\n---\n(.*)\z')
        if (-not $m.Success) {
            $problems.Add('no YAML frontmatter: the file must start with a --- line, the keys, and a closing --- line')
        }
        else {
            $front = $m.Groups[1].Value
            $body = $m.Groups[2].Value

            $keys = @{}
            foreach ($line in ($front -split "`n")) {
                if (-not $line.Trim()) { continue }
                $k = [regex]::Match($line, '^([A-Za-z][A-Za-z-]*):\s*(.*)$')
                if ($k.Success) { $keys[$k.Groups[1].Value] = $k.Groups[2].Value.Trim() }
                else { $problems.Add("frontmatter line is not 'key: value' on a single line: $line") }
            }
            foreach ($key in $keys.Keys) {
                if ($allowedKeys -notcontains $key) { $problems.Add("unexpected frontmatter key '$key'") }
            }

            # name
            if (-not $keys.ContainsKey('name') -or -not $keys['name']) { $problems.Add("frontmatter has no 'name'") }
            else {
                $name = $keys['name'].Trim('"', "'")
                if ($name -cne $dir.Name) { $problems.Add("name '$name' does not match the folder name '$($dir.Name)'") }
                if ($name -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { $problems.Add("name '$name' must be lowercase letters, digits and single hyphens") }
                if ($name.Length -gt 64) { $problems.Add("name is $($name.Length) characters, the maximum is 64") }
            }

            # description
            if (-not $keys.ContainsKey('description') -or -not $keys['description']) { $problems.Add("frontmatter has no 'description'") }
            else {
                $desc = $keys['description']
                $quoted = $desc.Length -ge 2 -and $desc.StartsWith('"') -and $desc.EndsWith('"')
                if ($quoted) { $desc = $desc.Substring(1, $desc.Length - 2) }
                else {
                    if ($desc -match ': ') { $problems.Add("description contains ': ' (colon and space), which breaks YAML unless the whole value is in double quotes") }
                    if ($desc -match ' #') { $problems.Add("description contains ' #', which YAML reads as a comment unless the whole value is in double quotes") }
                    if ($desc -match '^[\[\{\*&!\|>''%@`]') { $problems.Add('description starts with a character that has a special meaning in YAML') }
                }
                if ($desc -match '[<>]') { $problems.Add('description contains < or >') }
                if ($desc.Length -gt 1024) { $problems.Add("description is $($desc.Length) characters, the maximum is 1024") }
                if ($desc.Length -lt 80) { $warnings.Add("description is only $($desc.Length) characters: does it say when to use the skill?") }
            }

            # body
            $bodyLines = @($body -split "`n")
            $nonEmpty = @($bodyLines | Where-Object { $_.Trim() }).Count
            if ($nonEmpty -lt 5) { $problems.Add("the body has only $nonEmpty non-empty lines") }
            if ($bodyLines.Count -gt 500) { $warnings.Add("the body is $($bodyLines.Count) lines: move detail into a references/ file") }

            $source = [regex]::Match($body, '(?ms)^## Source[ \t]*\n(.*?)(?=^## |\z)')
            if (-not $source.Success) { $problems.Add("no '## Source' section") }
            elseif (-not $source.Groups[1].Value.Trim()) { $problems.Add("the '## Source' section is empty") }
            else {
                $sourceLines = @($source.Groups[1].Value -split "`n" | Where-Object { $_.Trim() }).Count
                if ($sourceLines -gt 14) { $warnings.Add("the Source section is $sourceLines lines: it is loaded on every use, keep it to about ten") }
            }

            $related = [regex]::Match($body, '(?ms)^## Related skills[ \t]*\n(.*?)(?=^## |\z)')
            if ($related.Success) {
                foreach ($ref in [regex]::Matches($related.Groups[1].Value, '`([a-z0-9]+(?:-[a-z0-9]+)*)`')) {
                    $refName = $ref.Groups[1].Value
                    if ($refName -eq $dir.Name) { $warnings.Add('Related skills lists the skill itself') }
                    elseif ($known -notcontains $refName) { $problems.Add("Related skills names '$refName', which is not a folder in created-skills") }
                }
            }

            # wording that only makes sense to someone who saw the source
            $outsideSource = $body
            if ($source.Success) { $outsideSource = $body.Remove($source.Index, $source.Length) }
            foreach ($phrase in 'the speaker', 'the presenter', 'the video', 'the talk', 'the transcript', 'as mentioned') {
                if ($outsideSource -match [regex]::Escape($phrase)) { $warnings.Add("mentions '$phrase' outside the Source section") }
            }
            # case-sensitive and whole-word, so "metodo" is not taken for a TODO
            if ($text -cmatch '\b(TODO|TBD|FIXME)\b') { $warnings.Add('contains a TODO/TBD/FIXME marker') }
        }
    }

    if ($null -eq $readme) { $warnings.Add('created-skills has no README.md to list this skill in') }
    elseif ($readme -notmatch [regex]::Escape("($($dir.Name)/SKILL.md)")) { $warnings.Add("no row in README.md links to $($dir.Name)/SKILL.md") }

    if ($problems.Count -gt 0) {
        $failed++
        Write-Host "FAIL  $($dir.Name)"
        foreach ($p in $problems) { Write-Host "        $p" }
    }
    else {
        Write-Host "ok    $($dir.Name)"
    }
    foreach ($w in $warnings) { $warned++; Write-Host "        warn: $w" }
}

Write-Host ''
Write-Host "$($dirs.Count) checked, $failed failed, $warned warnings"
if ($failed -gt 0) { exit 1 }
exit 0
