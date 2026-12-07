function proxy_on {
    $env:HTTP_PROXY  = "http://127.0.0.1:7890"
    $env:HTTPS_PROXY = "http://127.0.0.1:7890"
    $env:NO_PROXY    = "localhost,127.0.0.1,::1"

    Write-Host "Proxy enabled: 127.0.0.1:7890"
}

function proxy_off {
    Remove-Item Env:HTTP_PROXY -ErrorAction SilentlyContinue
    Remove-Item Env:HTTPS_PROXY -ErrorAction SilentlyContinue
    Remove-Item Env:NO_PROXY -ErrorAction SilentlyContinue

    Write-Host "Proxy disabled"
}