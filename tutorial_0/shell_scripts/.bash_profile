WHICH_TCSH=`which tcsh`

if [ $WHICH_TCSH != "" ] ; then
	echo "tcsh found - switching..."
	/bin/tcsh
fi
