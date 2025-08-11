# ==============================================================================
# Demo based on the initial asset https://godotengine.org/asset-library/asset/127
# Basic application showing how to use CEF inside Godot with a 3D scene and mouse
# and keyboard events.
# ==============================================================================

extends Control

# URL
const HOME_PAGE = "https://google.com"
#const RADIO_PAGE = "https://www.programmes-radio.com/fr/stream-e8BxeoRhsz9jY9mXXRiFTE/ecouter-KPJK"

# The current browser as Godot node
@onready var current_browser = null
# Memorize if the mouse was pressed
@onready var mouse_pressed: bool = false


# ==============================================================================
# Callback when a download file is updated
# ==============================================================================
func _on_download_updated(file, percentage, browser):
	$AcceptDialog.title = "Downloading!"
	$AcceptDialog.dialog_text = file + " " + str(percentage) + " %"
	$AcceptDialog.popup_centered(Vector2(0, 0))
	$AcceptDialog.show()
	

# ==============================================================================
# Callback when a page has ended to load with success (200): we print a message
# ==============================================================================
func _on_page_loaded(browser):
	var L = $Panel/VBox/HBox/BrowserList
	var H = $Panel/VBox/HBox/TextEdit
	var url = browser.get_url()
	var url_stripped = url
	if len(url) > 20:
		url_stripped = url.substr(0, 17) + "..."
	L.set_item_text(L.get_selected_id(), url_stripped)
	H.text = url
	print("Browser named '" + browser.name + "' inserted on list at index " + str(L.get_selected_id()) + ": " + url)
	# Logging from browser instance
	#browser.log_warning("This is an example warning")
	pass

# ==============================================================================
# Callback when a page has ended to load with failure.
# Display an error message in a generated HTML page, using data URI.
# List of error are defined in the following file:
# gdcef/addons/gdcef/thirdparty/cef_binary/include/base/internal/cef_net_error_list.h
# ==============================================================================
func _on_page_failed_loading(err_code, err_msg, browser):
	var html = "<html><body bgcolor=\"white\">" \
		+"<h2>Failed to load URL " + browser.get_url() + "!</h2>" \
		+"<p>Error code: " + str(err_code) + "</p>" \
		+"<p>Error message: " + err_msg + "!</p>" \
		+"</body></html>"
	browser.load_data_uri(html, "text/html")
	pass

# ==============================================================================
# Create a new browser and return it or return null if failed.
# ==============================================================================
func create_browser(url):
	# Wait one frame for the texture rect to get its size
	await get_tree().process_frame

	# See API.md for more details. Possible browser configuration is:
	# {
	#   "frame_rate": 30,
	#   "javascript": true,
	#   "javascript_close_windows": false,
	#   "javascript_access_clipboard": false,
	#   "javascript_dom_paste": false,
	#   "image_loading": true,
	#   "databases": true,
	#   "webgl": true,
	#   "allow_downloads": false,
	#   "download_folder": "res://",
	#   "user_gesture_required": true,
	# }
	var browser = $CEF.create_browser(url, $Panel/VBox/TextureRect,
		{
			"javascript": true,
			"webgl": true,
			"user_gesture_required": true
		})
	if browser == null:
		$Panel/VBox/HBox2/Info.set_text($CEF.get_error())
		return null

	# Loading callbacks
	browser.connect("on_page_loaded", _on_page_loaded)
	browser.connect("on_page_failed_loading", _on_page_failed_loading)
	browser.connect("on_download_updated", _on_download_updated)

	# Add the URL to the list
	$Panel/VBox/HBox/BrowserList.add_item(url)
	$Panel/VBox/HBox/BrowserList.select($Panel/VBox/HBox/BrowserList.get_item_count() - 1)
	print("Browser named '" + browser.name + "' created with URL " + url)
	return browser

# ==============================================================================
# Search the desired by its name. Return the browser as Godot node or null if
# not found.
# ==============================================================================
func get_browser(name):
	if not $CEF.is_alive():
		return null
	var browser = $CEF.get_node(name)
	if browser == null:
		$Panel/VBox/HBox2/Info.set_text("Unknown browser with name '" + name + "'")
		return null
	return browser

####
#### Top menu
####

# ==============================================================================
# Create a new browser node. Note: Godot does not show children nodes so you
# will not see created browsers as sub nodes.
# ==============================================================================
func _on_Add_pressed():
	var browser = await create_browser("https://google.com")
	if browser != null:
		current_browser = browser
	pass

# ==============================================================================
# Home button pressed: load a local HTML document.
# ==============================================================================
func _on_Home_pressed():
	if current_browser != null:
		current_browser.load_url(HOME_PAGE)
	pass

# ==============================================================================
# Go to the URL given by the text edit widget.
# ==============================================================================
func _on_go_pressed():
	if current_browser != null:
		current_browser.load_url($Panel/VBox/HBox/TextEdit.text)
	pass

# ==============================================================================
# Reload the current page
# ==============================================================================
func _on_refresh_pressed():
	if current_browser == null:
		return
	current_browser.reload()
	pass

# ==============================================================================
# Go to previously visited page
# ==============================================================================
func _on_Prev_pressed():
	if current_browser != null:
		current_browser.previous_page()
	pass

# ==============================================================================
# Go to next visited page
# ==============================================================================
func _on_Next_pressed():
	if current_browser != null:
		current_browser.next_page()
	pass

const schizo_levels = {
	0: "BORING",
	1: "Bright",
	2: "Colorful",
	3: "Intense",
	4: "Moist",
	5: "Seizure"
	
}
func _on_Schizo_changed(value):
	print(value)
	$Panel/VBox/HBox2/SeizometerLevel.text = schizo_levels[int(value)]
	for level_category in ($Panel/VBox/TextureRect).get_children():
		var enabled = int(level_category.name) <= value
		print(level_category.name, enabled)
		level_category.visible = enabled
			

# ==============================================================================
# Select the new desired browser from the list of tabs.
# ==============================================================================
func _on_BrowserList_item_selected(index):
	current_browser = get_browser(str(index))
	if current_browser != null:
		$Panel/VBox/TextureRect.texture = current_browser.get_texture()
	pass

####
#### Bottom menu
####

# ==============================================================================
# Color button pressed: present a pop-up to change the background color
# ==============================================================================
func _on_BGColor_pressed():
	if $ColorPopup.visible:
		$ColorPopup.popup_hide()
	else:
		$ColorPopup.popup_centered(Vector2(0, 0))
	pass

# ==============================================================================
# Color picker changed: inject javascript to change the background color
# ==============================================================================
func _on_ColorPicker_color_changed(color):
	if current_browser != null:
		var js_string = 'document.body.style.background = "#%s"' % color.to_html(false)
		current_browser.execute_javascript(js_string)
	pass

# ==============================================================================
# Mute/unmute the sound
# ==============================================================================
func _on_mute_pressed():
	if current_browser == null:
		return
	current_browser.set_muted($Panel/VBox/HBox2/Mute.button_pressed)
	$AudioStreamPlayer2D.stream_paused = $Panel/VBox/HBox2/Mute.button_pressed
	pass

# ==============================================================================
# Block/Unblock adds
# ==============================================================================
func _on_add_blocker_pressed() -> void:
	if current_browser == null:
		return
	current_browser.enable_ad_block($Panel/VBox/HBox2/AddBlocker.button_pressed)
	pass

####
#### CEF inputs
####

# ==============================================================================
# Get mouse events and broadcast them to CEF
# ==============================================================================
func _on_TextureRect_gui_input(event):
	if current_browser == null:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			current_browser.set_mouse_wheel_vertical(2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			current_browser.set_mouse_wheel_vertical(-2)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			mouse_pressed = event.pressed
			if mouse_pressed:
				current_browser.set_mouse_left_down()
			else:
				current_browser.set_mouse_left_up()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			mouse_pressed = event.pressed
			if mouse_pressed:
				current_browser.set_mouse_right_down()
			else:
				current_browser.set_mouse_right_up()
		else:
			mouse_pressed = event.pressed
			if mouse_pressed:
				current_browser.set_mouse_middle_down()
			else:
				current_browser.set_mouse_middle_up()
	elif event is InputEventMouseMotion:
		if mouse_pressed:
			current_browser.set_mouse_left_down()
		current_browser.set_mouse_moved(event.position.x, event.position.y)
	pass

# ==============================================================================
# Make the CEF browser reacts from keyboard events.
# ==============================================================================
func _input(event):
	if current_browser == null:
		return
	if event is InputEventKey:
		if event.is_command_or_control_pressed() && event.pressed && not event.echo:
			if event.keycode == KEY_S:
				# Will call the callback 'on_html_content_requested'
				current_browser.request_html_content()
			# FIXME copy()/paste() inside a Godot text entry will freeze the application
			# https://github.com/chromiumembedded/cef/issues/3117
			#if event.keycode == KEY_C:
			#	current_browser.copy()
			#elif event.keycode == KEY_V:
			#	current_browser.paste()
			#elif event.keycode == KEY_X:
			#	current_browser.cut()
			#elif event.keycode == KEY_DELETE:
			#	current_browser.delete()
			#elif event.keycode == KEY_Z:
			#	current_browser.undo()
			#elif event.shift_pressed && event.keycode == KEY_Z:
			#	current_browser.redo()
		else:
			current_browser.set_key_pressed(
				event.unicode if event.unicode != 0 else event.keycode,
				event.pressed, event.shift_pressed, event.alt_pressed,
				event.is_command_or_control_pressed())
	pass

# ==============================================================================
# Windows has resized
# ==============================================================================
func _on_texture_rect_resized():
	if current_browser == null:
		return
	current_browser.resize($Panel/VBox/TextureRect.get_size())
	pass

####
#### Godot
####

# ==============================================================================
# Create a single browser named "current_browser" that is attached as child node to $CEF.
# ==============================================================================
func _ready():
	_on_Schizo_changed(0)

	# See API.md for more details. CEF Configuration is:
	# {
	#   "incognito": false,
	#   "cache_path": resource_path / "cache",
	#   "root_cache_path": resource_path / "cache",
	#   "browser_subprocess_path": resource_path / SUBPROCESS_NAME,
	#   "log_file": resource_path / "debug.log",
	#   "log_severity": "warning",
	#   "remote_debugging_port": 7777,
	#   "remote_allow_origin": "*",
	#   "exception_stack_size": 5,
	#   "enable_media_stream": false,
	#   "user_gesture_required": true,
	#   "allow_downloads": false,
	#   "download_folder": "res://",
	#   "user_agent": "",
	# }
	#
	# Configure CEF. In incognito mode cache directories not used and in-memory
	# caches are used instead and no data is persisted to disk.
	#
	# artifacts: allows path such as "build" or "res://cef_artifacts/". Note that "res://"
	# will use ProjectSettings.globalize_path but exported projects don't support globalize_path:
	# https://docs.godotengine.org/en/3.5/classes/class_projectsettings.html#class-projectsettings-method-globalize-path
	if !$CEF.initialize({
			"incognito": true,
			"locale": "en-US",
			"enable_media_stream": true,
			"remote_debugging_port": 7777,
			"remote_allow_origin": "*"
		}):
		$Panel/VBox/HBox2/Info.set_text($CEF.get_error())
		push_error($CEF.get_error())
		return
	print("CEF version: " + $CEF.get_full_version())
	print("You are listening CEF native audio")

	# Logging from the main CEF instance
	#$CEF.log_info("This is an example info")
	#$CEF.log_warning("This is an example warning")

	# Wait one frame for the texture rect to get its size
	current_browser = await create_browser(HOME_PAGE)
	$AudioStreamPlayer2D.stream = AudioStreamGenerator.new()
	$AudioStreamPlayer2D.stream.set_buffer_length(1)
	$AudioStreamPlayer2D.playing = true
	current_browser.audio_stream = $AudioStreamPlayer2D.get_stream_playback()
	pass

# ==============================================================================
# $CEF is periodically updated
# ==============================================================================
func _process(_delta):
	pass


func _on_Addd_pressed() -> void:
	pass # Replace with function body.
