extends CanvasLayer

#Dialogue Stuff
@onready var dialogueBox: Control = $DialogueBox
@onready var dialogueText: Label = $DialogueBox/DialogueText

#Timer for Typing Animation
@onready var timer: Timer = $"../Timer"

#Typing Audio
@onready var typing_audio: AudioStreamPlayer2D = $"../Audios/TypingAudio"

#Audios for Ending
@onready var music: AudioStreamPlayer2D = $"../Audios/Music"
@onready var music_2: AudioStreamPlayer2D = $"../Audios/Music2"
@onready var crow: AudioStreamPlayer2D = $"../Audios/Crow"
@onready var crow_2: AudioStreamPlayer2D = $"../Audios/Crow2"
@onready var celebration: AudioStreamPlayer2D = $"../Audios/Celebration"
@onready var fire: AudioStreamPlayer2D = $"../Audios/Fire"
@onready var wind: AudioStreamPlayer2D = $"../Audios/Wind"

#Dialogue Array
var dialogueLines: Array[String] = [
	#Frame1
	"The rainy-season festival is a huge hit.",
	"The weekend-long event lifts your people's spirits, bringing joy and excitement throughout the village.",
	"The final day is a ball, open to people of all classes.",
	"You watch from a shadowy corner as your people dance to soft music, their beloved snails gliding in between them, shells decorated with festive streamers.",
	#Frame2
	"The sound is so subtle at first that you think you imagined it. A loud whirring sound has you looking to the sky.",
	"The torchlights flicker, some dying out with final triumphant sparks as birds swoop in from overhead, their riders clad in armor.",
	"Laughter turns to screams of panic as the soldiers' swords slash through the air overhead, sending people ducking for cover.",
	#Frame3
	"A torch falls to the ground in front of you, setting everything ablaze.",
	"All you feel is resignation as you back away from the flames.", 
	"You have failed your people.",
	""
]

#Current Dialogue Line
var currentLineIndex: int = 0

#Checks if Dialogue is Active
var isDialogueActive: bool = false

#To to make fade_in play once (And control stuff be played once im too lazy to name it something else)
var fade_in_played: bool = false

var audio_played: bool = false

#Frames and Animation Player
@onready var frame_1: TextureRect = $"../Images/Frame1"
@onready var frame_2: TextureRect = $"../Images/Frame2"
@onready var frame_3: TextureRect = $"../Images/Frame3"

@onready var fade_in_animation: AnimationPlayer = $"../FadeInAnimation"

#Ending Text
@onready var ending_text: Label = $"../Images/ending_text"

func _ready() -> void:
	
	#Hide Dialogue Box
	dialogueBox.hide()
	
	#Hide Ending Images
	frame_1.hide()
	frame_2.hide()
	frame_3.hide()
	
	#Hide Ending Text
	ending_text.hide()
	
	#Automatically Start Dialogue
	startDialogue()

func _process(delta: float) -> void:
	if currentLineIndex == 0 and not fade_in_played:
		frame_1.show()
		
		celebration.play()
		
		fade_in_animation.play("frame1_in")
		fade_in_played = true
	
	if currentLineIndex == 1:
		fade_in_played = false
	
	if currentLineIndex == 4 and not fade_in_played:
		fade_in_animation.play("frame1_out")
		
		wind.play()
		music.stop()
		
		frame_1.hide()
		
		frame_2.show()
		
		fade_in_animation.play("frame2_in")
		fade_in_played = true
	
	if currentLineIndex == 5:
		fade_in_played = false
	
	if currentLineIndex == 6 and not audio_played:
		crow.play()
		crow_2.play()
		
		music_2.play()
		
		audio_played = true
	
	if currentLineIndex == 7 and not fade_in_played:
		fade_in_animation.play("frame2_out")
		
		frame_2.hide()
		
		frame_3.show()
		
		fade_in_animation.play("frame3_in")
		fade_in_played = true
		audio_played = false
	
	if currentLineIndex == 8 and not audio_played:
		fade_in_played = false
		
		fire.play()
		
		audio_played = true
	
	if currentLineIndex == 10 and not fade_in_played:
		dialogueBox.hide()

		ending_text.show()
		
		fade_in_animation.play("ending_text_in")
		
		fade_in_played = true

func startDialogue():
	dialogueBox.show()
	
	isDialogueActive = true
	
	currentLineIndex = 0
	
	#Display First Dialogue
	dialogueText.text = dialogueLines[currentLineIndex]
	dialogueText.visible_characters = 0
	
	#Start Typing Animation
	timer.start()


func _input(event):
	if not isDialogueActive:
		return
	
	if event.is_action_pressed("mouse_click"):
		
		#Check if Dialogue is Still Typing
		if dialogueText.visible_ratio < 1:
			dialogueText.visible_characters = -1 #Show all the char in the text immediately
			timer.stop()
			return
		
		#Check if There Are More Dialogue Lines
		#-1 since we start the counting at 0 
		if currentLineIndex < dialogueLines.size() - 1:
			advanceDialogue()
		
		else:
			#Dialogue is Finished
			isDialogueActive = false
			dialogueBox.hide()
			timer.stop()


func advanceDialogue():
	currentLineIndex += 1
	
	#Updates to the next Line
	dialogueText.text = dialogueLines[currentLineIndex]
	
	#Reset Typing Animation
	dialogueText.visible_characters = 0
	
	#Start Typing Again
	timer.start()


func _on_timer_timeout() -> void:
	#get_total_character function -- > Gets the total number of characters in the Label
	if dialogueText.visible_characters < dialogueText.get_total_character_count(): #dialogueText is the current line we're on
		
		dialogueText.visible_characters += 1
		#Increase the words by 1
		
		#Play Typing Audio
		typing_audio.play()
		
	else:
		timer.stop() #Once all the words in the line have filled up the label
