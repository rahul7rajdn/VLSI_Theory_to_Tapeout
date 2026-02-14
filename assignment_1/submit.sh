#!/bin/bash
############################################################################
### Utility scripts to help automate student's RTL assignment submission ###
############################################################################

##############################
### STUDENT USERNAME START ###

# Edit your username here
username="USERNAME_GOES_HERE"

### STUDENT USERNAME END ###
############################

###################
### DO NOT EDIT ###
###################
submission_dir="/home/ece4804/autograder/submissions/assignment_1"
submission="$submission_dir/$username/"

# copy/update submission
rsync -av --exclude sim --exclude .git ./ $submission

# give permissions to autograder
chmod -R 770 $submission

# cd into submission and run checker
cd $submission

python3.12 scripts/validate_my_submission.cpython-312.pyc
###################
### DO NOT EDIT ###
###################