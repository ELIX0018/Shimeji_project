# Live2D 资源复制脚本
# 自动从 hiyori_free_en 目录复制资源到项目的 public/live2d 目录

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$sourcePath = Join-Path $scriptPath "..\hiyori_free_en\runtime"
$destPath = Join-Path $scriptPath "public\live2d"

Write-Host "========================================"
Write-Host "Live2D 资源复制脚本"
Write-Host "========================================"
Write-Host ""

# 检查源目录是否存在
if (-not (Test-Path $sourcePath)) {
    Write-Host "错误: 源目录不存在: $sourcePath" -ForegroundColor Red
    Write-Host "请确保脚本在正确的位置运行" -ForegroundColor Yellow
    exit 1
}

# 创建目标目录
if (-not (Test-Path $destPath)) {
    Write-Host "创建目标目录: $destPath" -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $destPath -Force | Out-Null
}

$motionPath = Join-Path $destPath "motion"
if (-not (Test-Path $motionPath)) {
    Write-Host "创建 motion 目录: $motionPath" -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $motionPath -Force | Out-Null
}

$texturePath = Join-Path $destPath "hiyori_free_t08.2048"
if (-not (Test-Path $texturePath)) {
    Write-Host "创建纹理目录: $texturePath" -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $texturePath -Force | Out-Null
}

Write-Host ""
Write-Host "开始复制文件..." -ForegroundColor Yellow

# 复制核心模型文件
$filesToCopy = @(
    @{Source="hiyori_free_t08.moc3"; Dest="hiyori_free_t08.moc3"},
    @{Source="hiyori_free_t08.cdi3.json"; Dest="hiyori_free_t08.cdi3.json"},
    @{Source="hiyori_free_t08.model3.json"; Dest="hiyori_free_t08.model3.json"},
    @{Source="hiyori_free_t08.physics3.json"; Dest="hiyori_free_t08.physics3.json"}
)

foreach ($file in $filesToCopy) {
    $srcFile = Join-Path $sourcePath $file.Source
    $destFile = Join-Path $destPath $file.Dest
    
    if (Test-Path $srcFile) {
        Copy-Item $srcFile $destFile -Force
        Write-Host "[OK] 复制: $($file.Source)" -ForegroundColor Green
    } else {
        Write-Host "[跳过] 文件不存在: $($file.Source)" -ForegroundColor Yellow
    }
}

# 复制纹理图片
$textureSrc = Join-Path $sourcePath "hiyori_free_t08.2048\texture_00.png"
$textureDest = Join-Path $texturePath "texture_00.png"

if (Test-Path $textureSrc) {
    Copy-Item $textureSrc $textureDest -Force
    Write-Host "[OK] 复制纹理: texture_00.png" -ForegroundColor Green
} else {
    Write-Host "[跳过] 纹理文件不存在" -ForegroundColor Yellow
}

# 复制所有 motion 文件
$motionFiles = Get-ChildItem (Join-Path $sourcePath "motion") -Filter "*.json" -ErrorAction SilentlyContinue

if ($motionFiles) {
    foreach ($motion in $motionFiles) {
        $destMotion = Join-Path $motionPath $motion.Name
        Copy-Item $motion.FullName $destMotion -Force
        Write-Host "[OK] 复制动画: $($motion.Name)" -ForegroundColor Green
    }
} else {
    Write-Host "[警告] 未找到 motion 文件" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================"
Write-Host "资源复制完成!" -ForegroundColor Green
Write-Host "========================================"
Write-Host ""
Write-Host "下一步操作:"
Write-Host "1. 运行: npm install"
Write-Host "2. 运行: npm run dev"
Write-Host "3. 打开浏览器访问: http://localhost:3000"
Write-Host ""
