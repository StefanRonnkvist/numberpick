$endpoint = 'https://stefanronnkvist.com/appdata.php'

function Show-Response($label, $response, $errorRecord) {
    if ($errorRecord) {
        $status = [int]$errorRecord.Exception.Response.StatusCode
        $reader = New-Object System.IO.StreamReader($errorRecord.Exception.Response.GetResponseStream())
        $body = $reader.ReadToEnd()
        Write-Output "$label -> HTTP $status : $body"
    } else {
        Write-Output "$label -> HTTP $([int]$response.StatusCode) : $($response.Content)"
    }
}

try {
    $gets = Invoke-WebRequest -Uri $endpoint -Method Get -TimeoutSec 30 -UseBasicParsing
    Show-Response 'GET' $gets $null
} catch {
    Show-Response 'GET' $null $_
}

$payload = @{
    developer = 'Stefan Ronnkvist'
    appName = 'Number Pick'
    packageName = 'com.stefanronnkvist.paid.numberpick'
    buildDate = (Get-Date).ToString('yyyy-MM-dd')
}
try {
    $post = Invoke-WebRequest -Uri $endpoint -Method Post -Body $payload -TimeoutSec 30 -UseBasicParsing
    Show-Response 'POST form' $post $null
} catch {
    Show-Response 'POST form' $null $_
}

$old = @{
    developer = 'Stefan Ronnkvist'
    appName = 'Number Pick'
    packageName = $payload.packageName
    buildDate = '2000-01-01'
}
try {
    $post = Invoke-WebRequest -Uri $endpoint -Method Post -Body $old -TimeoutSec 30 -UseBasicParsing
    Show-Response 'POST stale' $post $null
} catch {
    Show-Response 'POST stale' $null $_
}

try {
    $post = Invoke-WebRequest -Uri $endpoint -Method Post -Body @{ developer = 'x'; appName = 'y' } -TimeoutSec 30 -UseBasicParsing
    Show-Response 'POST invalid' $post $null
} catch {
    Show-Response 'POST invalid' $null $_
}

$json = '{"developer":"Stefan Ronnkvist","appName":"Number Pick","packageName":"com.stefanronnkvist.paid.numberpick","buildDate":"2000-01-01"}'
try {
    $post = Invoke-WebRequest -Uri $endpoint -Method Post -Body $json -ContentType 'application/json' -TimeoutSec 30 -UseBasicParsing
    Show-Response 'POST json' $post $null
} catch {
    Show-Response 'POST json' $null $_
}

Write-Output 'CSV:'
Write-Output (Invoke-WebRequest -Uri 'https://stefanronnkvist.com/appdata.csv' -UseBasicParsing).Content
