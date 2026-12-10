# 各PCで一度だけ実行: ランチャーを GitHub から取得して配置＋ショートカット作成→初回起動（最新版をダウンロード）
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'SunanReport'
New-Item -ItemType Directory -Force -Path $root | Out-Null
$site = 'https://kquestjyouka-dotcom.github.io/sunanreport/desktop/'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$launcher = Join-Path $root 'launch.ps1'
try {
    $wc = New-Object System.Net.WebClient
    $wc.Headers['Cache-Control'] = 'no-cache'
    $wc.DownloadFile($site + 'launch.ps1?t=' + [DateTime]::UtcNow.Ticks, $launcher)
} catch {
    Write-Host ('ランチャーをダウンロードできません（インターネットにつながっているか確かめてください）: ' + $_.Exception.Message)
    Read-Host 'Enter で閉じる'; exit 1
}
Remove-Item -LiteralPath (Join-Path $root 'release_path.txt') -Force -ErrorAction SilentlyContinue   # 旧（Googleドライブ配布）の記録
$w = New-Object -ComObject WScript.Shell
$s = $w.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) '月報帳票.lnk'))
$s.TargetPath = 'powershell.exe'
$s.Arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $launcher + '"'
$s.WorkingDirectory = $root
$s.IconLocation = (Join-Path $root 'app\SunanReport.exe') + ',0'
$s.Save()
Write-Host '=== インストール完了。デスクトップ「月報帳票」から起動できます。 ==='
Write-Host '初回起動（最新版をダウンロード）します...'
& $launcher
