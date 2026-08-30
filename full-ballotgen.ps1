<#
full-ballotgen.ps1 is the script that drives the generation of
precinct sample ballot docx files. Activate one step at a time.
STEP0  - MANUAL - regexes, specimen extraction, etc.
STEP1  - ZONE PROCESSOR - Generate zone/precinct store.
STEP2  - BALLOT PROCESSOR - Generate ballot store for election.
STEP3  - ENDORSEMENT GENERATE - Generate all.endorsements.csv for further editing.
STEP4  - BALLOT GENERATE - Generate precinct docx files.
STEP5  - BALLOT ZIP - Zip those docx files into zip files for each zone.
TO activate a STEP, set STEPx value to 1, others to 0.
#>
$Step1 = 0
$Step2 = 0
$Step3 = 0
$Step4 = 1
$Step5 = 0

# GLOBAL VARIABLES
$Elections = ""
$Ballots = ""
$Zips = ""
$Zones = ""
# Log.levels: ALL, ERROR, WARN, INFO, DEBUG, TRACE
$JvmLog4jLevel  = @("-Dlog.level=ERROR", "-XX:+ShowCodeDetailsInExceptionMessages")
$JvmLog4jConfig = "-Dlog4j.configurationFile=./resources/log4j-file-config.xml"

# GLOBAL FUNCTIONS
# check that the environment variables are defined.
function Test-EnvVariables {
    if ($env:BALLOTGEN_VERSION) {
        Write-Host "BALLOTGEN_VERSION: $($env:BALLOTGEN_VERSION)"
    }
    else {
        Write-Host "BALLOTGEN_VERSION environment variable not defined -- Quitting.`n"
        exit 1
    }
}

# populate global variables as per BALLOTGEN_COUNTY.
function Set-Globals {
    $script:Elections = "_elections/2023-general"
    $script:Ballots = "_ballots"
    $script:Zips = "_zips"
    $script:Zones = "_zones"
    $script:VoterServicesSpecimenPdf = "General-2023.pdf"
    $script:VoterServicesSpecimenTxt = "General-2023.txt"
    $script:PrecinctsZonesCsv = "chester-precincts-zones.csv"
    $script:ZoneprocessorStore = "zoneprocessor-store"
    $script:BallotprocessorStore = "ballotprocessor-store"
}

# extract the text using PDFBox CLI utility (not used).
function Invoke-PDFExtract {
    param([string]$Path)
    Write-Host "Extracting text from $Path"
    java -jar ./PDFBOX/pdfbox-app-3.0.2.jar export:text -encoding UTF-8 "-i=$Path"
}

# save (archive) properties file.
function Save-PropertiesFile {
    param([string]$Path)
    $leaf = Split-Path -Leaf $Path
    Write-Host "Saving properties file $Path to $Elections/$leaf"
    Copy-Item $Path "../$Elections/$leaf"
}

# generate the zone store.
function Invoke-ZoneProcessor {
    param([string]$Arg1, [string]$Arg2)
    Write-Host "Creating zone store"
    Push-Location ./zoneprocessor -ErrorAction Stop
    java @JvmLog4jLevel $JvmLog4jConfig -jar "zoneprocessor-2.0.0-jar-with-dependencies.jar" "../$Arg1" "../$Arg2"
    Save-PropertiesFile "./resources/zoneprocessor.properties"
    Pop-Location
}

# generate the ballot store.
function Invoke-BallotProcessor {
    param([string]$Arg1, [string]$Arg2)
    Write-Host "Creating ballot store"
    Push-Location ./ballotprocessor -ErrorAction Stop
    java @JvmLog4jLevel $JvmLog4jConfig -jar "ballotprocessor-2.0.0-jar-with-dependencies.jar" "../$Arg1" "../$Arg2"
    Save-PropertiesFile "./resources/ballotprocessor.properties"
    Pop-Location
}

# generate the all.endorsements.csv file for further editing.
function Invoke-EndorsementGen {
    Write-Host "Generating all.endorsements.csv file"
    Push-Location ./endorsementgen -ErrorAction Stop
    java @JvmLog4jLevel $JvmLog4jConfig -jar "endorsementgen-$($env:BALLOTGEN_VERSION)-jar-with-dependencies.jar"
    # Save-PropertiesFile "./resources/endorsementgen.properties"
    Pop-Location
}

# generate the docx files for txt files in folder (parameter) using contests in folder (parameter).
function Invoke-BallotGen {
    param([string]$Arg1)
    Write-Host "Generating precinct docx files"
    Push-Location ./ballotgen -ErrorAction Stop
    java @JvmLog4jLevel $JvmLog4jConfig -jar "ballotgen-$($env:BALLOTGEN_VERSION)-jar-with-dependencies.jar" "../$Arg1"
    Save-PropertiesFile "./resources/ballotgen.properties"
    Pop-Location
}

# zip the docx files (and others) for a zone into a zip file in folder.
function Invoke-BallotZipper {
    param([string]$Arg1, [string]$Arg2)
    Push-Location ./ballotzipper -ErrorAction Stop
    java @JvmLog4jLevel $JvmLog4jConfig -jar "ballotzipper-2.0.0-jar-with-dependencies.jar" "../$Arg1" "../$Arg2"
    Save-PropertiesFile "./resources/ballotzipper.properties"
    Pop-Location
}

# STEP0 - MANUAL/GET INPUTS
Test-EnvVariables
Set-Globals

# STEP1 - ZONE PROCESSOR
if ($Step1) {
    Write-Host "STEP1 - ZONE PROCESSOR"
    Invoke-ZoneProcessor "$Zones/$PrecinctsZonesCsv" "$Zones/$ZoneprocessorStore"
}

# STEP2 - BALLOT PROCESSOR
if ($Step2) {
    Write-Host "STEP2 - BALLOT PROCESSOR"
    Invoke-BallotProcessor "$Elections/$VoterServicesSpecimenTxt" "$Elections/$BallotprocessorStore"
}

# STEP3 - ENDORSEMENT GENERATE
if ($Step3) {
    Write-Host "STEP3 - ENDORSEMENT GENERATE"
    Invoke-EndorsementGen
}

# STEP4 - BALLOT GENERATE
if ($Step4) {
    Write-Host "STEP4 - BALLOT GENERATE"
    Invoke-BallotGen "$Ballots"
}

# STEP5 - BALLOT ZIP
# Run BallotZipper to generate zip files in ./_zips
if ($Step5) {
    Write-Host "STEP5 - BALLOT ZIP"
    Invoke-BallotZipper "$Ballots" "$Zips"
}