param(
    [Parameter(Mandatory = $true)]
    [string]$MarkdownPath,

    [Parameter(Mandatory = $true)]
    [string]$DocxPath
)

$ErrorActionPreference = "Stop"

function Escape-Xml {
    param([AllowNull()][string]$Value)
    if ($null -eq $Value) { return "" }
    return [System.Security.SecurityElement]::Escape($Value)
}

function New-Run {
    param(
        [string]$Text,
        [bool]$Bold = $false,
        [string]$Style = ""
    )

    $safeText = Escape-Xml $Text
    $preserve = ""
    if ($Text.StartsWith(" ") -or $Text.EndsWith(" ")) {
        $preserve = ' xml:space="preserve"'
    }

    $props = ""
    if ($Bold -or $Style -ne "") {
        $styleXml = ""
        if ($Bold) { $styleXml += "<w:b/>" }
        if ($Style -eq "Code") {
            $styleXml += '<w:rFonts w:ascii="Consolas" w:hAnsi="Consolas"/><w:color w:val="333333"/>'
        }
        $props = "<w:rPr>$styleXml</w:rPr>"
    }

    return "<w:r>$props<w:t$preserve>$safeText</w:t></w:r>"
}

function Convert-InlineMarkdown {
    param([string]$Text)

    $result = ""
    $i = 0
    $backtick = [char]96
    while ($i -lt $Text.Length) {
        if ($Text.Substring($i).StartsWith("**")) {
            $end = $Text.IndexOf("**", $i + 2)
            if ($end -gt $i) {
                $result += New-Run -Text $Text.Substring($i + 2, $end - $i - 2) -Bold $true
                $i = $end + 2
                continue
            }
        }

        if ($Text[$i] -eq $backtick) {
            $end = $Text.IndexOf($backtick, $i + 1)
            if ($end -gt $i) {
                $result += New-Run -Text $Text.Substring($i + 1, $end - $i - 1) -Style "Code"
                $i = $end + 1
                continue
            }
        }

        $nextBold = $Text.IndexOf("**", $i)
        $nextCode = $Text.IndexOf($backtick, $i)
        $nexts = @($nextBold, $nextCode) | Where-Object { $_ -ge 0 }
        if ($nexts.Count -eq 0) {
            $next = $Text.Length
        } else {
            $next = ($nexts | Measure-Object -Minimum).Minimum
        }
        $result += New-Run -Text $Text.Substring($i, $next - $i)
        $i = $next
    }

    return $result
}

function New-Paragraph {
    param(
        [string]$Text = "",
        [string]$Style = "",
        [bool]$Bullet = $false,
        [bool]$Quote = $false,
        [bool]$Code = $false
    )

    $pPr = ""
    if ($Style -ne "" -or $Bullet -or $Quote -or $Code) {
        $inner = ""
        if ($Style -ne "") { $inner += "<w:pStyle w:val=`"$Style`"/>" }
        if ($Bullet) { $inner += '<w:numPr><w:ilvl w:val="0"/><w:numId w:val="1"/></w:numPr>' }
        if ($Quote) { $inner += '<w:ind w:left="720"/><w:color w:val="666666"/>' }
        if ($Code) { $inner += '<w:spacing w:before="80" w:after="80"/><w:shd w:val="clear" w:color="auto" w:fill="F3F4F6"/>' }
        $pPr = "<w:pPr>$inner</w:pPr>"
    }

    if ($Code) {
        $runs = New-Run -Text $Text -Style "Code"
    } else {
        $runs = Convert-InlineMarkdown -Text $Text
    }

    return "<w:p>$pPr$runs</w:p>"
}

function New-Table {
    param([array]$Rows)

    if ($Rows.Count -eq 0) { return "" }
    $xml = '<w:tbl><w:tblPr><w:tblStyle w:val="TableGrid"/><w:tblW w:w="0" w:type="auto"/><w:tblBorders><w:top w:val="single" w:sz="4" w:space="0" w:color="BFBFBF"/><w:left w:val="single" w:sz="4" w:space="0" w:color="BFBFBF"/><w:bottom w:val="single" w:sz="4" w:space="0" w:color="BFBFBF"/><w:right w:val="single" w:sz="4" w:space="0" w:color="BFBFBF"/><w:insideH w:val="single" w:sz="4" w:space="0" w:color="BFBFBF"/><w:insideV w:val="single" w:sz="4" w:space="0" w:color="BFBFBF"/></w:tblBorders></w:tblPr>'
    for ($r = 0; $r -lt $Rows.Count; $r++) {
        $xml += '<w:tr>'
        foreach ($cell in $Rows[$r]) {
            $shade = ""
            if ($r -eq 0) { $shade = '<w:shd w:val="clear" w:color="auto" w:fill="EDEDED"/>' }
            $xml += "<w:tc><w:tcPr><w:tcW w:w=`"2400`" w:type=`"dxa`"/>$shade</w:tcPr>"
            $xml += New-Paragraph -Text $cell
            $xml += '</w:tc>'
        }
        $xml += '</w:tr>'
    }
    $xml += '</w:tbl>'
    return $xml
}

$markdown = Get-Content -LiteralPath $MarkdownPath -Encoding UTF8
$body = ""
$tableRows = New-Object System.Collections.Generic.List[object]
$inCode = $false
$codeLines = New-Object System.Collections.Generic.List[string]

function Flush-Table {
    if ($script:tableRows.Count -gt 0) {
        $script:body += New-Table -Rows $script:tableRows.ToArray()
        $script:body += New-Paragraph
        $script:tableRows.Clear()
    }
}

foreach ($line in $markdown) {
    if ($line.Trim().StartsWith('```')) {
        if ($inCode) {
            Flush-Table
            foreach ($codeLine in $codeLines) {
                $body += New-Paragraph -Text $codeLine -Code $true
            }
            $body += New-Paragraph
            $codeLines.Clear()
            $inCode = $false
        } else {
            Flush-Table
            $inCode = $true
        }
        continue
    }

    if ($inCode) {
        $codeLines.Add($line)
        continue
    }

    if ($line.Trim() -match '^\|[- :|]+\|$') {
        continue
    }

    if ($line.Trim().StartsWith("|") -and $line.Trim().EndsWith("|")) {
        $cells = $line.Trim().Trim("|").Split("|") | ForEach-Object { $_.Trim() }
        $tableRows.Add([string[]]$cells)
        continue
    }

    Flush-Table

    if ($line.Trim() -eq "") {
        $body += New-Paragraph
    } elseif ($line.StartsWith("# ")) {
        $body += New-Paragraph -Text $line.Substring(2).Trim() -Style "Title"
    } elseif ($line.StartsWith("## ")) {
        $body += New-Paragraph -Text $line.Substring(3).Trim() -Style "Heading1"
    } elseif ($line.StartsWith("### ")) {
        $body += New-Paragraph -Text $line.Substring(4).Trim() -Style "Heading2"
    } elseif ($line.Trim().StartsWith("- ")) {
        $body += New-Paragraph -Text $line.Trim().Substring(2).Trim() -Bullet $true
    } elseif ($line.Trim() -match '^\d+\. ') {
        $body += New-Paragraph -Text ($line.Trim() -replace '^\d+\. ', '') -Bullet $true
    } elseif ($line.Trim().StartsWith("> ")) {
        $body += New-Paragraph -Text $line.Trim().Substring(2).Trim() -Quote $true
    } else {
        $body += New-Paragraph -Text $line.Trim()
    }
}

Flush-Table

$styles = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:qFormat/><w:rPr><w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/><w:sz w:val="22"/></w:rPr><w:pPr><w:spacing w:after="120"/></w:pPr></w:style>
  <w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/><w:qFormat/><w:rPr><w:b/><w:sz w:val="36"/></w:rPr><w:pPr><w:spacing w:after="240"/></w:pPr></w:style>
  <w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:rPr><w:b/><w:sz w:val="28"/></w:rPr><w:pPr><w:spacing w:before="240" w:after="120"/></w:pPr></w:style>
  <w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:rPr><w:b/><w:sz w:val="24"/></w:rPr><w:pPr><w:spacing w:before="180" w:after="100"/></w:pPr></w:style>
  <w:style w:type="table" w:styleId="TableGrid"><w:name w:val="Table Grid"/><w:basedOn w:val="TableNormal"/><w:uiPriority w:val="59"/><w:tblPr><w:tblBorders><w:top w:val="single" w:sz="4" w:space="0" w:color="auto"/><w:left w:val="single" w:sz="4" w:space="0" w:color="auto"/><w:bottom w:val="single" w:sz="4" w:space="0" w:color="auto"/><w:right w:val="single" w:sz="4" w:space="0" w:color="auto"/><w:insideH w:val="single" w:sz="4" w:space="0" w:color="auto"/><w:insideV w:val="single" w:sz="4" w:space="0" w:color="auto"/></w:tblBorders></w:tblPr></w:style>
</w:styles>
'@

$numbering = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:numbering xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:abstractNum w:abstractNumId="0">
    <w:multiLevelType w:val="hybridMultilevel"/>
    <w:lvl w:ilvl="0"><w:start w:val="1"/><w:numFmt w:val="bullet"/><w:lvlText w:val="•"/><w:lvlJc w:val="left"/><w:pPr><w:tabs><w:tab w:val="num" w:pos="720"/></w:tabs><w:ind w:left="720" w:hanging="360"/></w:pPr></w:lvl>
  </w:abstractNum>
  <w:num w:numId="1"><w:abstractNumId w:val="0"/></w:num>
</w:numbering>
'@

$document = @"
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">
  <w:body>
    $body
    <w:sectPr><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="1134" w:right="1134" w:bottom="1134" w:left="1134" w:header="708" w:footer="708" w:gutter="0"/></w:sectPr>
  </w:body>
</w:document>
"@

$contentTypes = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>
  <Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>
  <Override PartName="/word/numbering.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.numbering+xml"/>
</Types>
'@

$rootRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>
</Relationships>
'@

$docRels = @'
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/numbering" Target="numbering.xml"/>
</Relationships>
'@

$docxFullPath = [System.IO.Path]::GetFullPath($DocxPath)
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("docx_" + [System.Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir | Out-Null
New-Item -ItemType Directory -Path (Join-Path $tempDir "_rels") | Out-Null
New-Item -ItemType Directory -Path (Join-Path $tempDir "word") | Out-Null
New-Item -ItemType Directory -Path (Join-Path $tempDir "word/_rels") | Out-Null

Set-Content -LiteralPath (Join-Path $tempDir "[Content_Types].xml") -Value $contentTypes -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempDir "_rels/.rels") -Value $rootRels -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempDir "word/document.xml") -Value $document -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempDir "word/styles.xml") -Value $styles -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempDir "word/numbering.xml") -Value $numbering -Encoding UTF8
Set-Content -LiteralPath (Join-Path $tempDir "word/_rels/document.xml.rels") -Value $docRels -Encoding UTF8

if (Test-Path -LiteralPath $docxFullPath) {
    Remove-Item -LiteralPath $docxFullPath -Force
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::CreateFromDirectory($tempDir, $docxFullPath)
Remove-Item -LiteralPath $tempDir -Recurse -Force

Write-Host "Created $docxFullPath"
