#!/bin/bash
# Extract the text from Specimen PDF file using SpecimenExtractor
# Log.levels: ALL, ERROR, WARN, INFO, DEBUG, TRACE
JVM_LOG4J_LEVEL="-Dlog.level=ERROR -XX:+ShowCodeDetailsInExceptionMessages"
JVM_LOG4J_CONFIG="-Dlog4j.configurationFile=./resources/log4j-file-config.xml"

SPECIMEN="General-2023.pdf"
FILE="/Users/robert/Documents/Sample Ballot Production/SampleBallotGen-2.0.0/_elections/2023-general/${SPECIMEN}"

EXTRACTOR_DIR="./specimenextractor"
echo "Specimen Extractor: $FILE"
cd ${EXTRACTOR_DIR} || exit
java ${JVM_LOG4J_LEVEL} ${JVM_LOG4J_CONFIG} -jar specimenextractor-2.0.0-jar-with-dependencies.jar "$FILE"
cd .. || exit