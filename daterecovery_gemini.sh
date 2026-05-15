#!/bin/bash

if [ $# -eq 0 ] || [ $# -gt 3 ]; then
	printf "Usage: \ndump [path] [filename_filter] - for creating table \"file:modification_date\" \n\nrecover tablefile [path] - for recovery of dates of files\n"
else
	if [[ "$1" =~ "dump" ]]; then
		p="${2:-.}"
		g="${3:-}"
		
		find "$p" -maxdepth 5 -type f | grep "$g" | while IFS= read -r f; do
			tm=$(date -r "$f" +"%Y%m%d%H%M")
			printf "%s:%s\n" "${f##*/}" "$tm"
		done

	elif [[ "$1" =~ "recover" ]] && [ $# -ge 2 ] && [ -n "$2" ]; then
		tb="$2"
		p="${3:-.}"
		
		if [ ! -f "$tb" ]; then
			echo "Table file not found!"
			exit 1
		fi

		declare -A dates
		while IFS=':' read -r fname dtime; do
			dates["$fname"]="$dtime"
		done < "$tb"

		find "$p" -maxdepth 5 -type f | while IFS= read -r f; do
			fname="${f##*/}"
			if [[ -n "${dates[$fname]}" ]]; then
				echo "Found! $fname = ${dates[$fname]}"
				touch -a -m -t "${dates[$fname]}" "$f"
			else
				echo "timestamp modified not found for $f"
			fi
		done
	else
		echo "$0: Invalid arguments"
	fi
fi
