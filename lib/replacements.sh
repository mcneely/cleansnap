
declare -A replace_apps
replace_apps=( ["firefox"]="installFirefox" ["snap-store"]="installGnomeSoftware" )

declare -A replace_aliases
replace_aliases=( ["snap-store"]="gnome-software" )

# Snaps that must never be replaced with a deb.
runtime_skip_regex='^(base|core|core[0-9]+|snapd|gtk-common-themes)$'

replace () {
  local app="$1"

  if [ ${replace_apps[$app]+x} ]; then
    echo "Installing Non-Snap $app";
    ${replace_apps[$app]};
    return;
  fi

  if [[ "$app" =~ $runtime_skip_regex ]]; then
    echo "Skipping replacement for runtime/base snap: $app";
    return;
  fi

  if [ "$(getDistroPackageManager)" != "apt" ]; then
    echo "Skipping replacement for $app: unsupported package manager '$(getDistroPackageManager)'";
    return;
  fi

  replaceGeneric "$app";
}

replaceGeneric () {
  local app="$1"
  local pkg="${replace_aliases[$app]:-$app}"

  if ! apt-cache policy "$pkg" >/dev/null 2>&1; then
    echo "Skipping $app: no apt candidate for '$pkg'";
    return;
  fi

  local candidate
  candidate=$(apt-cache policy "$pkg" | grep -m1 '^\s*Candidate:' | awk '{print $2}')
  if [ -z "$candidate" ] || [ "$candidate" == "(none)" ]; then
    echo "Skipping $app: no candidate version for '$pkg'";
    return;
  fi

  if apt-cache show "$pkg" 2>/dev/null | grep -qi '^Transitional: yes'; then
    echo "Skipping $app: '$pkg' is a transitional dummy package";
    return;
  fi

  if apt-cache show "$pkg" 2>/dev/null | grep -qiE 'snapd|snap-transitional'; then
    echo "Skipping $app: '$pkg' appears to be sourced from snapd";
    return;
  fi

  echo "Installing Non-Snap $app (package: $pkg)";
  sudo apt install -y "$pkg";
}

installFirefox () {
  if [ "$(getDistroPackageManager)" == "apt" ]; then
    DISTRO=$(getDistro);
    sudo cat << EOF | sudo tee -a /etc/apt/preferences.d/firefox.pref >/dev/null
Package: firefox*
Pin: release o=$DISTRO*
Pin-Priority: -1
EOF
sudo add-apt-repository ppa:mozillateam/ppa;
sudo apt update
sudo apt install firefox
  fi
}

installGnomeSoftware () {
  if [ "$(getDistroPackageManager)" == "apt" ]; then
    echo "Installing gnome-software";
    sudo apt install --install-suggests gnome-software
  fi
}
