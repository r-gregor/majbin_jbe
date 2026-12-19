#! /usr/bin/env bash
# fname: ff-onetablink-launch.sh
# descpt: open onetablinks in Firefox with fzf list from external file
# 20261201 v9
# last: 20261201
# ---

# === GLOBALS ===
# SRCDIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
unset llist
declare -A llist
unset num_selected
num_selected=0

# === FUNCTIONS ===
usage() {
	printf "[!] usage: ff-onetablink-launch <'*onetab*txt' file>\n\n"
}

FZFCMD() {
	# fzf -e --reverse
	fzf -e --reverse --height=50% --border=rounded
}

load_ff_onetablinks_data_from_file() {
	data="${1}"
	while IFS= read -r LINE; do
		if [ "${#LINE}" -lt 2 ]; then
			continue
		fi

		converted_line="$(echo "$LINE" | sed -e 's/\([^ ]\+\) | \(.*\)/\1;\2/' -e 's/([[:digit:]]\+) //' -e '/\S/!d')"
		url=${converted_line%%;*}
		dscr=${converted_line#*;}

		llist["${url}"]="${dscr}"

	done < "${data}"
}

ff_onetablink_launch() {
	# selection=$( (for descrp in "${llist[@]}"; do echo "${descrp}"; done; echo '----'; echo 'Quit') | FZFCMD ) #v4
	selection=$( (for descrp in "${llist[@]}"; do echo "${descrp}"; done | sort; echo '----'; echo 'Quit') | FZFCMD ) #v4

	#v4
	if [ "${selection}" == "" ]; then
		printf "[!] nothing selected\n\n"
		exit 0
	fi

	if  [ "${selection}" == "----" ]; then
		return
	fi

	if [ "${selection}" == "Quit" ]; then
		if [ "${num_selected}" -eq 0 ]; then
			printf "[!] nothing selected\n\n"
		fi
		printf "\n"
		exit 0
	fi

	# run
	for URL in "${!llist[@]}"; do
		if [[ "${llist["${URL}"]}" =~ "${selection}" ]]; then #v8
			printf "[i] selected: %s\n" "${selection}" #v4
			# cygstart "${FFCMD}" "${URL}"
			(nohup ${FFCMD} "${URL}" &) > /dev/null 2>&1
		fi
	done
}

# === MAIN ===
if [ $# -ne 1 ]; then
	usage
	exit
else
	fjl="$1"
	if [ ! -f "${fjl}" ]; then
		printf "%s\n\n" "[e] No such file: ${fjl}"
		exit
	fi
	load_ff_onetablinks_data_from_file "${fjl}"
fi

while true; do
	ff_onetablink_launch
done

printf "\n"

