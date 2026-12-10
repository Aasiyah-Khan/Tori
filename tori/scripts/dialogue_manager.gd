extends CanvasLayer
#MAIN NOTES (THESE ARE NOT CONNECTED TO THE NPC'S IN THE SCENES:
#THESE ARE THE POTRAITS
#NPC1 = VILLAGER
#NPC2 = LIEUTENANT
#NPC3 = SOCIAL CITIZEN
#NPC4 = SEER
#NPC5 = WEALTHY CITIZEN
#ADVISOR = ADVISOR

#Signal for NPC Deletion once Dialogue is over
signal dialogue_finished #THIS WILL BE SENT TO THE FUNCTION IN npcScript

#Dialogue Stuff
@onready var dialogueBox: Control = $DialogueBox
@onready var dialogueText: Label = $DialogueBox/DialogueText

#Player Dialogue Borders
@onready var border_1: ColorRect = $DialogueBox/Border1
@onready var border_2: ColorRect = $DialogueBox/Border2
@onready var border_3: ColorRect = $DialogueBox/Border3
@onready var border_4: ColorRect = $DialogueBox/Border4

#NPC NPC Borders
@onready var npc_1_border: TextureRect = $"NPC Images/NPC1Border"
@onready var npc_2_border: TextureRect = $"NPC Images/NPC2Border"
@onready var npc_3_border: TextureRect = $"NPC Images/NPC3Border"
@onready var npc_4_border: TextureRect = $"NPC Images/NPC4Border"
@onready var npc_5_border: TextureRect = $"NPC Images/NPC5Border"
@onready var advisor_border: TextureRect = $"NPC Images/AdvisorBorder"

#NPC Border Bools
var npc1_border_is_active: bool = false
var npc2_border_is_active: bool = false
var npc3_border_is_active: bool = false
var npc4_border_is_active: bool = false
var npc5_border_is_active: bool = false
var advisor_border_is_active: bool = false

#Dialogue Buttons
@onready var green_button: Area2D = $ButtonContainer/GreenButton
@onready var red_button: Area2D = $ButtonContainer/RedButton

#Dialogue Choices
#Green or Red
var currentDialogueData: DialogueData #This is the class name thats in dialogue data script

#Check if choices should appear
var showChoicesAfterDialogue: bool = false

#Timer for Typing Animation
@onready var timer: Timer = $Timer

#Array Organiztion
var dialogueLines: Array[String] = []
var currentLineIndex: int = 0
var isDialogueActive: bool = false

#Will be used to make dialogueBox disappear after convo is over
#Checks when convo is over
#Also allows the npc to disappear as well
var branchDialogueFinished: bool = false #tracks whether the GREEN or RED response dialogue has finished
var isBranchDialogue: bool = false #checks whether the player is currently reading a response dialogue

#ANIMATION FOR PPL POPPING UP LIKE PERSONA

#NPC Images
@onready var npc_1: TextureRect = $"NPC Images/NPC1"
@onready var npc_2: TextureRect = $"NPC Images/NPC2"
@onready var npc_3: TextureRect = $"NPC Images/NPC3"
@onready var npc_4: TextureRect = $"NPC Images/NPC4"
@onready var npc_5: TextureRect = $"NPC Images/NPC5"
@onready var advisor_npc: TextureRect = $"NPC Images/AdvisorNPC"

#Animation Players
@onready var npc_1_animation_player: AnimationPlayer = $NPC1_AnimationPlayer
@onready var npc_2_animation_player: AnimationPlayer = $NPC2_AnimationPlayer
@onready var npc_3_animation_player: AnimationPlayer = $NPC3_AnimationPlayer
@onready var npc_4_animation_player: AnimationPlayer = $NPC4_AnimationPlayer
@onready var npc_5_animation_player: AnimationPlayer = $NPC5_AnimationPlayer
@onready var advisor_npc_animation_player: AnimationPlayer = $AdvisorNPC_AnimationPlayer

#Current NPC Portrait
var current_npc_portrait: TextureRect
var current_npc_animation_player: AnimationPlayer

#Choice Text
@onready var green_text: Label = $ChoiceText/GreenText
@onready var red_text: Label = $ChoiceText/RedText

#Typing Audio
@onready var typing_audio: AudioStreamPlayer2D = $TypingAudio

#Checks if the Advisor portrait is currently visible
var advisor_portrait_active = false

func _ready() -> void:
	#Controlling UI
	dialogueBox.visible = false
	green_button.visible = false
	red_button.visible = false
	
	npc_1.hide()
	npc_2.hide()
	npc_3.hide()
	npc_4.hide()
	npc_5.hide()
	advisor_npc.hide()
	
	green_text.hide()
	red_text.hide()
	
	#Hide Player/NPC Borders
	border_1.hide()
	border_2.hide()
	border_3.hide()
	border_4.hide()
	npc_1_border.hide()
	npc_2_border.hide()
	npc_3_border.hide()
	npc_4_border.hide()
	npc_5_border.hide()
	advisor_border.hide()
	
	#Connect button signals
	#THIS IS WHERE WE GET THE SIGNAL FROM THE BUTTONS AND ITS THEN CONNECTED TO THIS FUNCTION IN THE ()
	green_button.choice_selected.connect(_on_dialogue_button_selected)
	red_button.choice_selected.connect(_on_dialogue_button_selected)

#data: DialogueData means the function receives a DialogueData Resource (it can be multiple and you can assign resources to different npc's)
#A resource is like a regular node but it contains the dialogue for us and we can edit it in the inspector
#The resource's behaviors are edited in the dialogue_data script
func startDialogue(data: DialogueData):
	currentDialogueData = data #initialization, it sends the npc's dialogue information into your DialogueManager
	branchDialogueFinished = false #no branch dialogue is finished
	isBranchDialogue = false #we are not reading a green or red response

	dialogueLines = data.openingDialogue #Opening dialogue is shown first and we store its dialogue into the array
	currentLineIndex = 0 #we start at the beginning of course
	
	isDialogueActive = true #used to control input like our mouse clicks and makes dialogue active
	showChoicesAfterDialogue = true #tells the dialogue system that GREEN and RED choices should appear after the opening dialogue
	
	#Clear previous dialogue text
	dialogueText.text = ""
	dialogueText.visible_characters = 0
	
	#UI Control
	dialogueBox.visible = true
	green_button.visible = false
	red_button.visible = false
	
	green_text.hide()
	red_text.hide()
	
	#Hide both portraits first
	npc_1.hide()
	npc_2.hide()
	npc_3.hide()
	npc_4.hide()
	npc_5.hide()
	advisor_npc.hide()
	
	#Reset Advisor
	advisor_portrait_active = false
	
	#Reset NPC Border Bools
	npc1_border_is_active = false
	npc2_border_is_active = false
	npc3_border_is_active = false
	npc4_border_is_active = false
	npc5_border_is_active = false
	advisor_border_is_active = false
	
	#Hide Player/NPC Borders AGAIN
	border_1.hide()
	border_2.hide()
	border_3.hide()
	border_4.hide()
	npc_1_border.hide()
	npc_2_border.hide()
	npc_3_border.hide()
	npc_4_border.hide()
	npc_5_border.hide()
	advisor_border.hide()
	
	#Select which NPC portrait to use
	select_npc_portrait()
	
	#Show the selected NPC portrait
	if currentDialogueData.useNPCPortrait == true:
		current_npc_portrait.show()
		current_npc_animation_player.play("pop_up")
		
		#Wait until the animation finishes
		await current_npc_animation_player.animation_finished
		
		#Activate the correct NPC border
		match currentDialogueData.NPCPortrait:
			0:
				npc1_border_is_active = true
			1:
				npc2_border_is_active = true
			2:
				npc3_border_is_active = true
			3:
				npc4_border_is_active = true
			4:
				npc5_border_is_active = true
	
	#Show Advisor immediately if enabled
	if currentDialogueData.useAdvisorPortrait == true:
		advisor_npc.show()
		advisor_npc_animation_player.play("pop_up")
		advisor_portrait_active = true
	
	#Check if Advisor should appear on the first line
	check_advisor_portrait()
	
	#Dialogue Text
	dialogueText.text = dialogueLines[currentLineIndex]
	
	#Check who's talking
	check_speaker()
	
	timer.start() #Used to create that typing animation and the time it takes to go to the next letter


func _input(event):
	if not isDialogueActive:
		return

	if event.is_action_pressed("mouse_click"):
		#Don't advance dialogue when buttons are visible
		if green_button.visible or red_button.visible:
			return

		#Check if the dialogue is still typing
		if dialogueText.visible_ratio < 1:
			dialogueText.visible_characters = -1
			timer.stop()
			return

		#Check if this is the final sentence
		if currentLineIndex == dialogueLines.size() - 1:
			if showChoicesAfterDialogue == true:
				green_button.visible = true
				red_button.visible = true

				green_text.text = currentDialogueData.greenChoiceText
				red_text.text = currentDialogueData.redChoiceText
				
				green_text.show()
				red_text.show()
			else:
				advanceDialogue()

		else:
			advanceDialogue()


func advanceDialogue():
	if currentLineIndex < dialogueLines.size() - 1:
		currentLineIndex += 1
		
		dialogueText.text = dialogueLines[currentLineIndex]
		
		#Check who's talking
		check_speaker()
		
		#Check if Advisor should appear on this line
		check_advisor_portrait()
		
		#Reset typing animation
		dialogueText.visible_characters = 0
		
		#Start typing again
		timer.start()

	else:
		isDialogueActive = false
		showChoicesAfterDialogue = false
		
		green_button.visible = false
		red_button.visible = false
		
		green_text.hide()
		red_text.hide()
		
		timer.stop()
		
		#Check if the GREEN or RED dialogue has finished
		if isBranchDialogue == true: 
			
			#Hide all npc/text borders:
			border_1.hide()
			border_2.hide()
			border_3.hide()
			border_4.hide()
			npc_1_border.hide()
			npc_2_border.hide()
			npc_3_border.hide()
			npc_4_border.hide()
			npc_5_border.hide()
			advisor_border.hide()
			
			#NPC Portrait Pop Down Animations
			if currentDialogueData.useNPCPortrait == true:
				current_npc_animation_player.play("pop_down")
			
			if advisor_portrait_active == true:
				advisor_npc_animation_player.play("pop_down")
			
			#Wait for the NPC Portrait animations to finish
			if currentDialogueData.useNPCPortrait == true:
				await current_npc_animation_player.animation_finished
			
			if advisor_portrait_active == true:
				await advisor_npc_animation_player.animation_finished
			
			#Hide all portraits
			npc_1.hide()
			npc_2.hide()
			npc_3.hide()
			npc_4.hide()
			npc_5.hide()
			advisor_npc.hide()
			
			
			#Hide dialogue box AFTER animations finish
			dialogueBox.hide()
			
			#Hide Buttons
			green_button.hide()
			red_button.hide()
			
			#Self Explanatory
			branchDialogueFinished = true
			
			#Tell NPCManager the conversation is finished
			dialogue_finished.emit()


func _on_timer_timeout() -> void:
	if dialogueText.visible_characters < dialogueText.get_total_character_count():
		dialogueText.visible_characters += 1
		typing_audio.play()
		

	else:
		timer.stop()
	
	#Only show choices after the final sentence has finished typing
	if currentLineIndex == dialogueLines.size() - 1 and dialogueText.visible_ratio >= 1:
		if showChoicesAfterDialogue == true:
			green_button.visible = true
			red_button.visible = true

			green_text.text = currentDialogueData.greenChoiceText
			red_text.text = currentDialogueData.redChoiceText

			green_text.show()
			red_text.show()


func _on_dialogue_button_selected(choice: String) -> void:
	#Testing
	print("Dialogue Manager received: ", choice)

	#Hide the choice text after a button is selected
	green_text.hide()
	red_text.hide()

	if choice == "GREEN":
		playBranchDialogue(currentDialogueData.greenDialogue)
		
	elif choice == "RED":
		playBranchDialogue(currentDialogueData.redDialogue)


func playBranchDialogue(lines: Array[String]):
	if lines.is_empty():
		print("There is no dialogue")
		return
	
	showChoicesAfterDialogue = false
	isBranchDialogue = true
	
	dialogueLines = lines
	currentLineIndex = 0

	green_button.visible = false
	red_button.visible = false
	green_text.hide()
	red_text.hide()
	
	dialogueText.show() #Show regular dialogue again

	dialogueText.text = dialogueLines[currentLineIndex]
	
	#Check who's talking
	check_speaker()
	
	dialogueText.visible_characters = 0

	isDialogueActive = true
	branchDialogueFinished = false
	timer.start()


#Checks if the Advisor should appear
func check_advisor_portrait():
	if advisor_portrait_active == false and isBranchDialogue == false:
		if currentDialogueData.advisorAppearsAtLine == currentLineIndex + 1:
			advisor_npc.show()
			advisor_npc_animation_player.play("pop_up")
			advisor_portrait_active = true
			
			#Wait for animation to finish
			await advisor_npc_animation_player.animation_finished
			
			#Activate Advisor Border
			advisor_border_is_active = true
			
			#Check who's talking again
			check_speaker()
	
	if advisor_portrait_active == true and isBranchDialogue == false:
		if currentDialogueData.advisorDisappearAtLine == currentLineIndex + 1:
			advisor_npc_animation_player.play("pop_down")
			
			await advisor_npc_animation_player.animation_finished
			advisor_npc.hide()
			advisor_portrait_active = false


func select_npc_portrait():
	#Match basically just assigns the order
	#Basically 0 is the first npc1
	#Similar to an array but you don't write whats in the array
	match currentDialogueData.NPCPortrait:
		0:
			current_npc_portrait = npc_1
			current_npc_animation_player = npc_1_animation_player

		1:
			current_npc_portrait = npc_2
			current_npc_animation_player = npc_2_animation_player

		2:
			current_npc_portrait = npc_3
			current_npc_animation_player = npc_3_animation_player
		
		3:
			current_npc_portrait = npc_4
			current_npc_animation_player = npc_4_animation_player
		
		4: 
			current_npc_portrait = npc_5
			current_npc_animation_player = npc_5_animation_player


#Checks who's currently talking
func check_speaker():
	#Hide all borders first
	border_1.hide()
	border_2.hide()
	border_3.hide()
	border_4.hide()
	npc_1_border.hide()
	npc_2_border.hide()
	npc_3_border.hide()
	npc_4_border.hide()
	npc_5_border.hide()
	advisor_border.hide()
	
	#Check if the player is talking (begin_with is a string function that checks what the string can start with and acts like a bool)
	if dialogueLines[currentLineIndex].begins_with("You"):
		
		#Show the borders
		border_1.show()
		border_2.show()
		border_3.show()
		border_4.show()
	
	else:
		
		#Hide the borders
		border_1.hide()
		border_2.hide()
		border_3.hide()
		border_4.hide()
	
	
	#Villager Border
	if dialogueLines[currentLineIndex].begins_with("Villager"):
		if npc1_border_is_active == true:
			npc_1_border.show()
		
		else:
			npc_1_border.hide()
	
	#Lieutenant Border
	elif dialogueLines[currentLineIndex].begins_with("Lieutenant"):
		if npc2_border_is_active == true:
			npc_2_border.show()
		
		else:
			npc_2_border.hide()
	
	#Social Citizen Border
	elif dialogueLines[currentLineIndex].begins_with("Social"):
		if npc3_border_is_active == true:
			npc_3_border.show()
		
		else:
			npc_3_border.hide()
	
	#Seer Border
	elif dialogueLines[currentLineIndex].begins_with("Seer"):
		if npc4_border_is_active == true:
			npc_4_border.show()
		
		else:
			npc_4_border.hide()
	
	#Diplomat Border
	elif dialogueLines[currentLineIndex].begins_with("Wealthy"):
		if npc5_border_is_active == true:
			npc_5_border.show()
	
		else:
			npc_5_border.hide()
	
	#Advisor Border
	elif dialogueLines[currentLineIndex].begins_with("Advisor"):
		if advisor_border_is_active == true:
			advisor_border.show()
		
		else:
			advisor_border.hide()
