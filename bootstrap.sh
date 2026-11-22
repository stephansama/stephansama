#!/usr/bin/env sh

script_dir="$(cd "$(dirname "$0")" && pwd)"
platform="$(uname)"

# returns success when running on a macbook (air/pro/etc.)
# hw.model is unreliable on apple silicon (e.g. "Mac14,2"), so use the model name
is_macbook() {
	[ "$platform" = "Darwin" ] || return 1
	system_profiler SPHardwareDataType 2>/dev/null | grep -q "Model Name: MacBook"
}

install_brewfile() {
	if command -v brew >/dev/null 2>&1; then
		echo "homebrew already installed skipping step"
	else
		/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
		# make brew available in this shell (apple silicon / intel locations)
		if [ -x /opt/homebrew/bin/brew ]; then
			eval "$(/opt/homebrew/bin/brew shellenv)"
		elif [ -x /usr/local/bin/brew ]; then
			eval "$(/usr/local/bin/brew shellenv)"
		fi
	fi

	brew bundle install --file "$script_dir/Brewfile"
}

if is_macbook; then
	install_brewfile
else
	echo "not a macbook skipping brewfile installation"
fi

if [ "$platform" = "Darwin" ]; then
	mise run setup:macos
elif [ "$platform" = "msys" ]; then
	echo "attempting to run dotfile configuration on windows. exiting because thats a bad idea"
	exit 1
else
	mise run setup:linux
fi
