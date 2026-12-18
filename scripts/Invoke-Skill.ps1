<#
.SYNOPSIS
PowerShell runner for standalone skill repository xnk-dangerous-goods-imdg-iata.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/xnk-dangerous-goods-imdg-iata'
)

$ErrorActionPreference = 'Stop'
$SkillId = '274'
$SkillSlug = 'xnk-dangerous-goods-imdg-iata'
$RepoUrl = 'https://github.com/vbc-official/xnk-dangerous-goods-imdg-iata.git'

$RequiredInputs = @(
    @{ Field = 'MSDS / SDS (Material Safety Data Sheet)'; Detail = 'Bản MSDS đầy đủ 16 mục (đặc biệt Mục 14 - Transport Information ghi rõ UN Number, Class, Packing Group).' },
    @{ Field = 'Phương thức vận chuyển'; Detail = 'Đường biển (IMDG) hay Đường hàng không (IATA - kiểm soát khắt khe hơn rất nhiều, đặc biệt với pin Lithium).' },
    @{ Field = 'Quy cách đóng gói & Trọng lượng'; Detail = 'Loại bao bì (thùng phuy, can nhựa, carton), dung tích mỗi đơn vị và tổng trọng lượng.' },
    @{ Field = 'Cảng đi / Cảng đến & Quy định chuyển tải'; Detail = 'Tuyến vận chuyển để kiểm tra hãng tàu hoặc cảng trung chuyển có hạn chế nhận nhóm hàng nguy hiểm (Class) đó không.' }
)
$Checklist = @(
    'Checklist kiểm tra MSDS 16 mục (tập trung Mục 2, 3, 9, 14).',
    'Hướng dẫn tra cứu mã UN, Class và Packing Group tương ứng yêu cầu bao bì UN.',
    'Quy trình xin duyệt Booking hàng nguy hiểm (DG) và lập tờ khai DGD.',
    'Danh mục kiểm tra riêng cho Pin Lithium (UN 38.3) và Khai báo hóa chất Việt Nam.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quy chuẩn đóng gói, MSDS và khai báo hàng nguy hiểm (IMDG/IATA)'
            Category = 'Xuất Nhập Khẩu, Hải quan & Logistics'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
