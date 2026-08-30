# update-binaries.ps1 refresh the jar files for BallotGen
# Note: These are fat jars with dependencies included.
$BallotgenVersion = "2.0.0"
if ($BallotgenVersion) {
    Write-Host "`nBALLOTGEN_VERSION: $BallotgenVersion`n"
}
else {
    Write-Host "`nBALLOTGEN_VERSION environment variable not defined -- Quitting.`n"
    exit 0
}

# List of binaries
# NOTE: update these paths to their Windows equivalents (e.g. C:\Users\...)
$ReleaseFolder            = "C:\Users\robert\Documents\Sample Ballot Production\SampleBallotGen-$BallotgenVersion"
$SpecimenextractorFolder  = "C:\Users\robert\git\workspace-ballotgen\ballotgen-parent\specimenextractor\target"
$Specimenextractor        = "specimenextractor-$BallotgenVersion-jar-with-dependencies.jar"
$ZoneprocessorFolder      = "C:\Users\robert\git\workspace-ballotgen\ballotgen-parent\zoneprocessor\target"
$Zoneprocessor            = "zoneprocessor-$BallotgenVersion-jar-with-dependencies.jar"
$BallotprocessorFolder    = "C:\Users\robert\git\workspace-ballotgen\ballotgen-parent\ballotprocessor\target"
$Ballotprocessor          = "ballotprocessor-$BallotgenVersion-jar-with-dependencies.jar"
$EndorsementgenFolder     = "C:\Users\robert\git\workspace-ballotgen\ballotgen-parent\endorsementgen\target"
$Endorsementgen           = "endorsementgen-$BallotgenVersion-jar-with-dependencies.jar"
$BallotgenFolder          = "C:\Users\robert\git\workspace-ballotgen\ballotgen-parent\ballotgen\target"
$Ballotgen                = "ballotgen-$BallotgenVersion-jar-with-dependencies.jar"
$BallotzipperFolder       = "C:\Users\robert\git\workspace-ballotgen\ballotgen-parent\ballotzipper\target"
$Ballotzipper             = "ballotzipper-$BallotgenVersion-jar-with-dependencies.jar"

# Copy-FileIfNewer - copy File1 to File2 only if it is newer (or File2 doesn't exist yet).
function Copy-FileIfNewer {
    param([string]$File1, [string]$File2)

    if (-not (Test-Path $File1)) {
        Write-Host "Source not found: $File1"
        return
    }

    $needsCopy = $true
    if (Test-Path $File2) {
        $needsCopy = (Get-Item $File1).LastWriteTime -gt (Get-Item $File2).LastWriteTime
    }

    if ($needsCopy) {
        Copy-Item -Path $File1 -Destination $File2 -Verbose
    }
}

# do all work in the release folder
Set-Location -Path $ReleaseFolder -ErrorAction Stop

# SPECIMENEXTRACTOR
$File1 = Join-Path $SpecimenextractorFolder $Specimenextractor
$File2 = Join-Path "specimenextractor" $Specimenextractor
Copy-FileIfNewer $File1 $File2

$File1 = Join-Path $ZoneprocessorFolder $Zoneprocessor
$File2 = Join-Path "zoneprocessor" $Zoneprocessor
Copy-FileIfNewer $File1 $File2

# ZONEPROCESSOR
$File1 = Join-Path $ZoneprocessorFolder $Zoneprocessor
$File2 = Join-Path "zoneprocessor" $Zoneprocessor
Copy-FileIfNewer $File1 $File2

# BALLOTPROCESSOR
$File1 = Join-Path $BallotprocessorFolder $Ballotprocessor
$File2 = Join-Path "ballotprocessor" $Ballotprocessor
Copy-FileIfNewer $File1 $File2

# ENDORSMENTGEN
$File1 = Join-Path $EndorsementgenFolder $Endorsementgen
$File2 = Join-Path "endorsementgen" $Endorsementgen
Copy-FileIfNewer $File1 $File2

# BALLOTGEN
$File1 = Join-Path $BallotgenFolder $Ballotgen
$File2 = Join-Path "ballotgen" $Ballotgen
Copy-FileIfNewer $File1 $File2

# BALLOTZIPPER
$File1 = Join-Path $BallotzipperFolder $Ballotzipper
$File2 = Join-Path "ballotzipper" $Ballotzipper
Copy-FileIfNewer $File1 $File2

Write-Host "DONE."