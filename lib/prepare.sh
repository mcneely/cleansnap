
declare -A prepare_apps
prepare_apps=( ["firefox"]="prepareFirefox" )

prepare () {
  if [ ${prepare_apps[$1]+x} ]; then
    echo "Running $1 prepare script.";
    ${prepare_apps[$1]};
  fi
}

prepareFirefox () {
    sudo systemctl stop var-snap-firefox-common-host\\x2dhunspell.mount;
    sudo systemctl disable var-snap-firefox-common-host\\x2dhunspell.mount;
}