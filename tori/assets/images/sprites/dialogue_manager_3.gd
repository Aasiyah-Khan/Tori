extends CanvasLayer

#Dialogue Stuff
@onready var dialogueBox: Control = $DialogueBox
@onready var dialogueText: Label = $DialogueBox/DialogueText

#Timer for Typing Animation
@onready var timer: Timer = $"../Timer"

#Typing Audio
@onready var typing_audio: AudioStreamPlayer2D = $"../Audios/TypingAudio"

#Audios for Ending
@onready var crow: AudioStreamPlayer2D = $"../Audios/Crow"
@onready var crow_2: AudioStreamPlayer2D = $"../Audios/Crow2"
@onready var crow_3: AudioStreamPlayer2D = $"../Audios/Crow3"
@onready var stab: AudioStreamPlayer2D = $"../Audios/Stab"

#Dialogue Array
var dialogueLines: Array[String] = [
	#Frame1
	"The world is eerily quiet at dawn as the villagers prepare for another morning.",
	"Only the sun’s light never reaches the village below.",
	"A dark cloud-shaped mass blots out all light, engulfing the world in darkness.",
	#Frame2
	"You step outside, head craned toward the sky as chaos unfurls around you.",
	"Your subjects are in panic, yet all you feel is… resigned.",
	"Your advisor is nowhere to be found.",
	#Frame3
	"The smell of gunpowder burns your nose; the world rocks beneath your feet.",
	"You feel the birds before you can see them, swooping in, riders with lances extended.",
	"You’re almost thrown off your feet as one stabs you, pain blossoming in your chest.",
	"As your vision dims, you only wish you could’ve done more for your people.",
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

		fade_in_animation.play("frame1_in")
		fade_in_played = true
	
	if currentLineIndex == 1:
		fade_in_played = false
	
	if currentLineIndex == 2 and not audio_played:
		crow.play()
		
		audio_played = true
	
	if currentLineIndex == 3 and not fade_in_played:
		fade_in_animation.play("frame1_out")
		
		frame_1.hide()
		
		frame_2.show()
		
		fade_in_animation.play("frame2_in")
		
		crow.play()
		crow_2.play()
		crow_3.play()
		
		fade_in_played = true
		audio_played = false
	
	if currentLineIndex == 4:
		fade_in_played = false
	
	if currentLineIndex == 6 and not fade_in_played:
		fade_in_animation.play("frame2_out")
		
		frame_2.hide()
		
		frame_3.show()
		
		fade_in_animation.play("frame3_in")
		fade_in_played = true
	
	if currentLineIndex == 7:
		fade_in_played = false
	
	if currentLineIndex == 8 and not audio_played:
		stab.play()
		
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
