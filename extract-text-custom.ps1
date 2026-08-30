# Extract the text from Specimen PDF file using SpecimenExtractor
# Log.levels: ALL, ERROR, WARN, INFO, DEBUG, TRACE

$JvmLog4jLevel  = @("-Dlog.level=ERROR", "-XX:+ShowCodeDetailsInExceptionMessages")
$JvmLog4jConfig = "-Dlog4j.configurationFile=./resources/log4j-file-config.xml"

$Specimen = "General-2023.pdf"
$File = "/Users/robert/Documents/Sample Ballot Production/SampleBallotGen-2.0.0/_elections/2023-general/$Specimen"

$ExtractorDir = "./specimenextractor"
Write-Host "Specimen Extractor: $File"

Push-Location $ExtractorDir -ErrorAction Stop

java @JvmLog4jLevel $JvmLog4jConfig -jar specimenextractor-2.0.0-jar-with-dependencies.jar "$File"

Pop-Location