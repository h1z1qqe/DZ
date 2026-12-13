$dir = 'D:\TOOLS\work\labs_out\lab23'
"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  Lab23 backup task executed on $env:COMPUTERNAME" | Add-Content "$dir\backup_log.txt" -Encoding UTF8