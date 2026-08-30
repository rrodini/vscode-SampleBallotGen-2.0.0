#!/bin/bash
# update_binaries.sh refresh the jar files for BallotGen
# Note: These are fat jars with dependencies included.
BALLOTGEN_VERSION="2.0.0"
if [ -n "$BALLOTGEN_VERSION" ]; then
  echo -e "\nBALLOTGEN_VERSION: ${BALLOTGEN_VERSION}\n"
else 
  echo -e "\nBALLOTGEN_VERSION environment variable not defined -- Quitting.\n"
  exit 0
fi
# List of binaries
RELEASE_FOLDER=/Users/robert/Documents/"Sample Ballot Production"/SampleBallotGen-${BALLOTGEN_VERSION}
SPECIMENEXTRACTOR_FOLDER=/Users/robert/git/workspace-ballotgen/ballotgen-parent/specimenextractor/target
SPECIMENEXTRACTOR="specimenextractor-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"
ZONEPROCESSOR_FOLDER=/Users/robert/git/workspace-ballotgen/ballotgen-parent/zoneprocessor/target
ZONEPROCESSOR="zoneprocessor-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"
BALLOTPROCESSOR_FOLDER=/Users/robert/git/workspace-ballotgen/ballotgen-parent/ballotprocessor/target
BALLOTPROCESSOR="ballotprocessor-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"
ENDORSMENTGEN_FOLDER=/Users/robert/git/workspace-ballotgen/ballotgen-parent/endorsementgen/target
ENDORSMENTGEN="endorsementgen-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"
BALLOTGEN_FOLDER=/Users/robert/git/workspace-ballotgen/ballotgen-parent/ballotgen/target
BALLOTGEN="ballotgen-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"
BALLOTZIPPER_FOLDER=/Users/robert/git/workspace-ballotgen/ballotgen-parent/ballotzipper/target
BALLOTZIPPER="ballotzipper-${BALLOTGEN_VERSION}-jar-with-dependencies.jar"

# copy_file - copy FILE1 to FILE2 only if it is newer.
copy_file() {
  if [ $1 -nt $2 ]
  then
  cp -v $1 $2
  fi
}

# do all work in the release folder
cd "$RELEASE_FOLDER" || exit

# SPECIMENEXTRACTOR
FILE1="${SPECIMENEXTRACTOR_FOLDER}/$SPECIMENEXTRACTOR"
FILE2="specimenextractor/$SPECIMENEXTRACTOR"
copy_file $FILE1 $FILE2

FILE1="${ZONEPROCESSOR_FOLDER}/$ZONEPROCESSOR"
FILE2="zoneprocessor/$ZONEPROCESSOR"
copy_file $FILE1 $FILE2

# ZONEPROCESSOR
FILE1="${ZONEPROCESSOR_FOLDER}/$ZONEPROCESSOR"
FILE2="zoneprocessor/$ZONEPROCESSOR"
copy_file $FILE1 $FILE2

# BALLOTPROCESSOR
FILE1="${BALLOTPROCESSOR_FOLDER}/$BALLOTPROCESSOR"
FILE2="ballotprocessor/$BALLOTPROCESSOR"
copy_file $FILE1 $FILE2

# ENDORSMENTGEN
FILE1="${ENDORSMENTGEN_FOLDER}/$ENDORSMENTGEN"
FILE2="endorsementgen/$ENDORSMENTGEN"
copy_file $FILE1 $FILE2

# BALLOTGEN
FILE1="${BALLOTGEN_FOLDER}/$BALLOTGEN"
FILE2="ballotgen/$BALLOTGEN"
copy_file $FILE1 $FILE2

# BALLOTZIPPER
FILE1="${BALLOTZIPPER_FOLDER}/$BALLOTZIPPER"
FILE2="ballotzipper/$BALLOTZIPPER"
copy_file $FILE1 $FILE2

echo "DONE."
