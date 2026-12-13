$ErrorActionPreference = 'Stop'
$root = (Get-Item -LiteralPath $PSScriptRoot).Parent.Parent.FullName
$dir = Join-Path $root 'private'
$header = Join-Path $dir 'customgram_api.h'
if (Test-Path -LiteralPath $header) {
    throw 'Credentials already exist. Move the old private header to a secure location before replacing it.'
}
if (!(Test-Path -LiteralPath $dir)) {
    New-Item -ItemType Directory -Path $dir | Out-Null
}
if ((Get-Item -LiteralPath $dir).Attributes -band [IO.FileAttributes]::ReparsePoint) {
    throw 'The private folder must not be a junction or symbolic link.'
}
$sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
$acl = New-Object Security.AccessControl.DirectorySecurity
$acl.SetAccessRuleProtection($true, $false)
$acl.SetOwner($sid)
$rule = New-Object Security.AccessControl.FileSystemAccessRule($sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
$acl.AddAccessRule($rule)
Set-Acl -LiteralPath $dir -AclObject $acl
$appId = Read-Host 'Local Telegram api_id (digits)'
if ($appId -notmatch '^[1-9][0-9]{0,9}$' -or [long]$appId -gt 2147483647) {
    throw 'Invalid api_id'
}
$secret = Read-Host 'Local Telegram api_hash (hidden)' -AsSecureString
$ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secret)
try {
    $value = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    if ($value -notmatch '^[0-9a-fA-F]{32}$') { throw 'Invalid api_hash' }
    $source = 'constexpr auto ApiId = ' + $appId + ';' + [Environment]::NewLine +
        'constexpr auto ApiHash = "' + $value + '";' + [Environment]::NewLine
    $writer = [IO.File]::Open($header, 'CreateNew', 'Write', 'None')
    try {
        $bytes = [Text.Encoding]::ASCII.GetBytes($source)
        $writer.Write($bytes, 0, $bytes.Length)
    } finally {
        $writer.Dispose()
    }
    Write-Host 'Private local header created. Do not share the header, binaries or build output.'
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    $secret.Dispose()
    $source = $value = $bytes = $null
}
