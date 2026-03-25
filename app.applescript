-- Extract iPhone Audio
-- Double-click to open, pick video files, get WAV audio next to originals

on run
	set chosenFiles to choose file with prompt "Select iPhone video files to extract audio from:" of type {"com.apple.quicktime-movie", "public.mpeg-4", "public.movie"} with multiple selections allowed

	-- Get path to the binary inside this app bundle
	set myPath to (path to me as text)
	set toolPath to POSIX path of myPath & "Contents/MacOS/extract_iphone_audio"

	set fileCount to count of chosenFiles
	set successCount to 0

	display notification "Processing " & fileCount & " file(s)..." with title "Extract iPhone Audio"

	repeat with chosenFile in chosenFiles
		set filePath to POSIX path of (chosenFile as text)

		try
			set cmdResult to do shell script quoted form of toolPath & " " & quoted form of filePath
			if cmdResult contains "OK:" then
				set successCount to successCount + 1
			end if
		end try
	end repeat

	if successCount is equal to fileCount then
		display dialog "Done! " & successCount & " audio file(s) extracted." & return & return & "WAV files saved next to the original videos." buttons {"OK"} default button "OK" with title "Extract iPhone Audio" with icon note
	else if successCount > 0 then
		display dialog "Extracted " & successCount & " of " & fileCount & " files." & return & "Some files could not be processed." buttons {"OK"} default button "OK" with title "Extract iPhone Audio" with icon caution
	else
		display dialog "Could not extract audio from the selected files." & return & return & "Make sure you selected iPhone video files." buttons {"OK"} default button "OK" with title "Extract iPhone Audio" with icon stop
	end if
end run
