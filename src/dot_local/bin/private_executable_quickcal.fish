#!/usr/bin/env fish
# Use a text editor to invoke `khal new` multiple times.
#
# Each line in the text buffer will be treated as arguments passed to khal.
# Separate arguments with tabs. By default, khal operates on today. See khal(1)
# for more information on the options you may use.

# Arguments given to this script will automatically be prepended to each
# invocation of `khal new`. For example, to add events for tomorrow, use
#
#    quickcal.fish tomorrow
#
# The contents of the text buffer will be copied to your clipboard, so that
# if khal fails, you won't lose the contents.
#
# A random URL will be assigned to the event (like a jj change id)
# so you can easily `khal edit` specific events.

set TMPFILE (mktemp --suffix=.khal)

function die -d "Clean up temp files, then exit with a certain status code."
	rm "$TMPFILE"
	exit $argv
end

if test -n "$argv"
    printf "\n\n# %s" "$argv" > "$TMPFILE"
end

"$EDITOR" "$TMPFILE"; or die $status

if not test -s "$TMPFILE"
	die 1
end

cat "$TMPFILE" | cb -i
for line in (cat "$TMPFILE" | string trim | string split "\n")
    if printf "$line" | grep -c "#" > /dev/null
        continue
    end
	if test -n "$line"
        set EVENT_ID (openssl rand -hex 4 | tr "0123456789abcdef" 'zyxwvutsrqponmlk' | head -c 5)
		khal new --url "@$EVENT_ID" $argv (echo "$line" | string split (printf "\t")); or die $status
	end
end

die 0
