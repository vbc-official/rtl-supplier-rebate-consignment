<#
.SYNOPSIS
PowerShell runner for standalone skill repository rtl-supplier-rebate-consignment.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/rtl-supplier-rebate-consignment'
)

$ErrorActionPreference = 'Stop'
$SkillId = '219'
$SkillSlug = 'rtl-supplier-rebate-consignment'
$RepoUrl = 'https://github.com/vbc-official/rtl-supplier-rebate-consignment.git'

$RequiredInputs = @(
    @{ Field = 'Hợp đồng Ký gửi / Thỏa thuận Thương mại'; Detail = 'Các điều khoản về quyền sở hữu hàng, chu kỳ đối soát bán hàng, thời hạn trả hàng tồn không bán được và các bậc thưởng Rebate.' },
    @{ Field = 'Cấu trúc bậc thưởng (Rebate Tiers)'; Detail = 'Mốc doanh số mua vào (Sell-in) hoặc bán ra (Sell-out) theo tháng/quý/năm và % chiết khấu tương ứng từng bậc.' },
    @{ Field = 'Dữ liệu nhập xuất tồn & Mua hàng'; Detail = 'Số lượng hàng ký gửi nhập vào, số lượng đã bán trong kỳ, số lượng trả lại và tổng giá trị đơn hàng đã mua từ NCC.' },
    @{ Field = 'Chứng từ hóa đơn liên quan'; Detail = 'Phiếu xuất kho kiêm vận chuyển nội bộ/Phiếu gửi hàng ký gửi và Hóa đơn GTGT đối soát cuối kỳ.' }
)
$Checklist = @(
    'Quy trình quản lý nhập - bán - kiểm kê - trả lại đối với Hàng ký gửi (Consignment SOP).',
    'Mẫu Bảng kê đối soát hàng ký gửi định kỳ gửi Nhà cung cấp.',
    'Bảng theo dõi tiến độ và tính toán Chiết khấu thương mại / Thưởng doanh số (Rebate Tracker).',
    'Checklist chứng từ hóa đơn đối với hàng ký gửi và khoản chiết khấu thương mại.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Quản lý hàng ký gửi (Consignment) và chiết khấu thưởng doanh số NCC'
            Category = 'Bán lẻ, POS, Kho vận & Chuỗi cung ứng'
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
