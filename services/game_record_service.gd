## The game record service keeps a persistent CSV log at [constant PATH] with one
## row per play through of the game. Other scripts assign the record's variables
## directly while a game is played, then call [method write] to append them as a
## row:
##
## - The game manager sets debug, player_count, start_date_time, flavor_id, and
##   flavor_display_name when a new game starts.
## - The game manager sets end_date_time and finished = true, then writes, when
##   the last level is cleared.
## - The game manager sets end_date_time and finished = false, then writes, when
##   a game is abandoned during play or the success transition.
##
## The following data are recorded:
##
## - debug: bool (stored as int with 0 false, 1 true, -1 unset)
## - player_count: int
## - start_date_time: String
## - end_date_time: String
## - finished: bool (stored as int with 0 false, 1 true, -1 unset)
## - flavor_id: String
## - flavor_display_name: String
##
## Public methods:
##
## - GameRecordService.write : Append the current record to the CSV file,
##   creating the file with a header row if it does not exist, then reset the
##   record to its default values.
## - GameRecordService.export : Copy the CSV file to Downloads.
## - GameRecordService.delete : Delete the CSV file from app storage.
extends Node

# These constants are for default values. If they appear in the log, then
# something may have gone wrong. DEBUG and FINISHED are stored as integers, but
# are derived from boolean values with 0 being false and 1 being true.
const DEBUG := -1
const PLAYER_COUNT := -1
const START_DATE_TIME := ""
const END_DATE_TIME := ""
const FINISHED := -1
const FLAVOR_ID := ""
const FLAVOR_DISPLAY_NAME := ""

const PATH = "user://record.csv"
const HEADERS = [
	"debug",
	"player_count",
	"start_date_time",
	"end_date_time",
	"finished",
	"flavor_id",
	"flavor_display_name",
]

var debug: int ## Whether the game was played with debug mode active, from bool.
var player_count: int ## The number of players who played the game.
var start_date_time: String ## The local date time when the game started.
var end_date_time: String ## The local date time when the game ended.
var finished: int ## Whether the game was finished, from bool.
var flavor_id: String ## The unique ID of the played flavor.
var flavor_display_name: String ## The display name of the played flavor.


func _ready():
	# Set default values when ready.
	_clear()


## Append the current record to the CSV file, then reset the record to its
## default values if the write succeeded.
func write() -> void:
	var mode = FileAccess.READ_WRITE if FileAccess.file_exists(PATH) else FileAccess.WRITE
	var file = FileAccess.open(PATH, mode)
	if file == null:
		push_error("Failed to open CSV file: %s" % str(FileAccess.get_open_error()))
	else:
		if mode == FileAccess.WRITE:
			file.store_csv_line(HEADERS)
		file.seek_end()
		var written: bool = file.store_csv_line([
			str(debug),
			player_count,
			start_date_time,
			end_date_time,
			str(finished),
			flavor_id,
			flavor_display_name,
		])
		if not written:
			push_error("Failed to append row to CSV file %s: %s" % [PATH, file.get_error()])
		else:
			_clear()
		file.close()


## Reset all record variables to their default values.
func _clear() -> void:
	debug = DEBUG
	player_count = PLAYER_COUNT
	start_date_time = START_DATE_TIME
	end_date_time = END_DATE_TIME
	finished = FINISHED
	flavor_id = FLAVOR_ID
	flavor_display_name = FLAVOR_DISPLAY_NAME


## Export the existing record of games as CSV file to user-accessible storage.
## The file will be named following the pattern `YYYY-MM-DDTHH-MM-SS.csv` where
## the current date time as of the function call is used.
func export() -> Error:
	if not FileAccess.file_exists(PATH):
		push_error("No game record exists to export.")
		return ERR_FILE_NOT_FOUND

	var downloads := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS, true)
	if downloads.is_empty():
		push_error("Downloads folder is unavailable.")
		return ERR_UNAVAILABLE

	var timestamp := Time.get_datetime_string_from_system().replace(":", "-")
	var destination := downloads.path_join("%s.csv" % timestamp)

	if FileAccess.file_exists(destination):
		push_error("Export already exists: %s" % destination)
		return ERR_ALREADY_EXISTS

	var result := DirAccess.copy_absolute(PATH, destination)
	if result != OK:
		push_error("Export to %s failed: %s" % [destination, result])
	else:
		print("Game record exported to %s" % destination)
	return result


## Delete the stored record without affecting exported copies or in-memory data.
func delete() -> Error:
	if not FileAccess.file_exists(PATH):
		push_error("No game record exists to delete.")
		return ERR_FILE_NOT_FOUND

	var result := DirAccess.remove_absolute(PATH)
	if result != OK:
		push_error("Failed to delete game record %s: %s" % [PATH, result])
	return result
