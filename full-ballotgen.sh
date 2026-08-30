#!/bin/bash
#
# fullballotgen.sh is the script that drives the generation of
# precinct sample ballot docx files. Activate one step at a time.
# STEP0  - MANUAL - regexes, specimen extraction, etc.
# STEP1  - ZONE PROCESSOR - Generate zone/precinct store.
# STEP2  - BALLOT PROCESSOR - Generate ballot store for election.
# STEP3  - ENDORSEMENT GENERATE - Generate all.endorsements.csv for further editing.
# STEP4  - BALLOT GENERATE - Generate precinct docx files.
# STEP5  - BALLOT ZIP - Zip those docx files into zip files for each zone.
# TO activate a STEP, set STEPx value to 1, others to 0.
STEP1=0
STEP2=0
STEP3=0
STEP4=1
STEP5=0

# GLOBAL VARIABLES
ELECTION=""
BALLOTS=""
ZIPS=""
ZONES=""
# Log.levels: ALL, ERROR, WARN, INFO, DEBUG, TRACE
JVM_LOG4J_LEVEL="-Dlog.level=ERROR -XX:+ShowCodeDetailsInExceptionMessages"
JVM_LOG4J_CONFIG="-Dlog4j.configurationFile=./resources/log4j-file-config.xml"

# GLOBAL FUNCTIONS
# check that the environment variables are defined.
run_check_env_variables() {
    if [ -n "${BALLOTGEN_VERSION}" ]; then
    echo -e "BALLOTGEN_VERSION: ${BALLOTGEN_VERSION}"
    else 
    echo -e "BALLOTGEN_VERSION environment variable not defined -- Quitting.\n"
    exit 1
    fi
}
# populate global variables as per BALLOTGEN_COUNTY.
run_populate_globals() {
    ELECTION="_elections/2023-general"
    BALLOTS="_ballots"
    ZIPS="_zips"
    ZONES="_zones"
    VOTER_SERVICES_SPECIMEN_PDF="General-2023.pdf"
    VOTER_SERVICES_SPECIMEN_TXT="General-2023.txt"
    PRECINCTS_ZONES_CSV="chester-precincts-zones.csv"
    ZONEPROCESSOR_STORE="zoneprocessor-store"
    BALLOTPROCESSOR_STORE="ballotprocessor-store"
}
# extract the text using PDFBox CLI utility (not used).
function run_PDF_extract() {
    printf '%s\n' "Extracting text from $1"
    java -jar ./PDFBOX/pdfbox-app-3.0.2.jar export:text -encoding UTF-8  -i="$1"
}
# save (archive) properties file.
function save_properties_file() {
    printf '%s\n' "Saving properties file $1 to ${ELECTION}/$(basename $1)"
    cp $1 "../${ELECTION}/$(basename $1)"
}
# generate the zone store.
function run_zoneprocessor() {
    printf '%s \n' "Creating zone store"
    cd ./zoneprocessor || exit
    java ${JVM_LOG4J_LEVEL} ${JVM_LOG4J_CONFIG} -jar "zoneprocessor-2.0.0-jar-with-dependencies.jar" ../$1 ../$2
    save_properties_file "./resources/zoneprocessor.properties"
    cd ..|| exit
}
# generate the ballot store.
function run_ballotprocessor() {
    printf '%s \n' "Creating ballot store"
    cd ./ballotprocessor || exit
    java ${JVM_LOG4J_LEVEL} ${JVM_LOG4J_CONFIG} -jar "ballotprocessor-2.0.0-jar-with-dependencies.jar" ../$1 ../$2
    save_properties_file "./resources/ballotprocessor.properties"
    cd ..|| exit
}
# generate the all.endorsements.csv file for further editing.
function run_endorsmentgen() {
    printf '%s \n' "Generating all.endorsements.csv file"
    cd endorsementgen
    java ${JVM_LOG4J_LEVEL} ${JVM_LOG4J_CONFIG} -jar "endorsementgen-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"
    #save_properties_file "./resources/endorsementgen.properties"
    cd .. || exit
}
# generate the docx files for txt files in folder (parameter) using contests in folder (parameter).
function run_ballotgen() {
    printf '%s \n' "Generating precinct docx files"
    # shellcheck disable=SC2164
    cd ballotgen
    java ${JVM_LOG4J_LEVEL} ${JVM_LOG4J_CONFIG} -jar "ballotgen-${BALLOTGEN_VERSION}-jar-with-dependencies.jar" ../$1
    save_properties_file "./resources/ballotgen.properties"
    cd .. || exit
}
# zip the docx files (and others) for a zone into a zip file in folder.
function run_ballotzipper() {
    cd ballotzipper
    java ${JVM_LOG4J_LEVEL} ${JVM_LOG4J_CONFIG} -jar "ballotzipper-2.0.0-jar-with-dependencies.jar" ../$1 ../$2
    save_properties_file "./resources/ballotzipper.properties"
    cd .. || exit
}
# STEP0 - MANUAL/GET INPUTS
run_check_env_variables
run_populate_globals

# STEP1 - ZONE PROCESSOR
if (( STEP1 ))
then
    echo "STEP1 - ZONE PROCESSOR";
    run_zoneprocessor "${ZONES}/${PRECINCTS_ZONES_CSV}" "${ZONES}/${ZONEPROCESSOR_STORE}"
fi

# STEP2 - BALLOT PROCESSOR
if (( STEP2 ))
then
    echo "STEP2 - BALLOT PROCESSOR";
    run_ballotprocessor "${ELECTION}/${VOTER_SERVICES_SPECIMEN_TXT}" "${ELECTION}/${BALLOTPROCESSOR_STORE}"
fi

# STEP3 - ENDORSEMENT GENERATE
if (( STEP3 ))
then
    echo "STEP3 - ENDORSEMENT GENERATE";
    run_endorsmentgen
fi

# STEP4 - BALLOT GENERATE
if (( STEP4 ))
then
    echo "STEP4 - BALLOT GENERATE";
    run_ballotgen "${BALLOTS}"
fi

# STEP5 - BALLOT ZIP
# Run BallotZipper to generate zip files in ./_zips
if (( STEP5 ))
then
    echo "STEP5 - BALLOT ZIP";
    run_ballotzipper "${BALLOTS}" "${ZIPS}"
fi