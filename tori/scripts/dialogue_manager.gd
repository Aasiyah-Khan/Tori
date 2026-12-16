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

signal advisor_private_talk_finished

signal advisor_second_private_talk_finished

#Dialogue Stuff
@onready var dialogueBox: Control = $DialogueBox
@onready var dialogueText: Label = $DialogueBox/DialogueText

#Player Dialogue Borders
@onready var border_1: ColorRect = $DialogueBox/Border1
@onready var border_2: ColorRect = $DialogueBox/Border2
@onready var border_3: ColorRect = $DialogueBox/Border3
@onready var border_4: ColorRect = $DialogueBox/Border4

#NPC Borders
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

#NPC Voices
@onready var npc_voice: AudioStreamPlayer2D = $NPCAudio/NPCVoice

#Typing Audio
@onready var typing_audio: AudioStreamPlayer2D = $TypingAudio

#Checks if the Advisor portrait is currently visible
var advisor_portrait_active = false

#Checks if the Advisor private conversation has started
var advisor_private_talk_started = false

#Checks if we are currently in the Advisor private conversation
var is_advisor_private_talk = false

#Checks if we are currently in the 2nd Advisor private conversation
var is_second_advisor_private_talk = false

#Transition Background
@onready var color_rect: ColorRect = $"Transition Scene/ColorRect"

#Week Text
@onready var week_text: Label = $WeekText/WeekText
@onready var comment: Label = $WeekText/Comment
@onready var animated_sprite_2d: AnimatedSprite2D = $WeekText/AnimatedSprite2D

#Animation Players
@onready var transition_animation: AnimationPlayer = $TransitionAnimation
@onready var transition_animation_2: AnimationPlayer = $TransitionAnimation2

#Checkpoint Timer
@onready var checkpoint_timer: Timer = $CheckpointTimer


#NPC Text (Remember Text)
@onready var villager_remember: Label = $RememberText/VillagerRemember
@onready var lieutenant_remember: Label = $RememberText/LieutenantRemember
@onready var social_remember: Label = $RememberText/SocialRemember
@onready var seer_remember: Label = $RememberText/SeerRemember
@onready var diplomat_remember: Label = $RememberText/DiplomatRemember
@onready var advisor_remember: Label = $RememberText/AdvisorRemember
@onready var villager_pleased: Label = $RememberText/VillagerPleased
@onready var lieutenant_respects: Label = $RememberText/LieutenantRespects
@onready var social_likes: Label = $RememberText/SocialLikes
@onready var seer_appreciates: Label = $RememberText/SeerAppreciates
@onready var diplomat_happy: Label = $RememberText/DiplomatHappy
@onready var advisor_approves: Label = $RememberText/AdvisorApproves
@onready var villager_unsatisfied: Label = $RememberText/VillagerUnsatisfied
@onready var lieutenant_d_respect: Label = $RememberText/LieutenantDRespect
@onready var social_dislikes: Label = $RememberText/SocialDislikes
@onready var seer_upset: Label = $RememberText/SeerUpset
@onready var diplomat_angry: Label = $RememberText/DiplomatAngry
@onready var advisor_disagrees: Label = $RememberText/AdvisorDisagrees

#Checks for Party Ending
var party_ending_selected: bool = false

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
	
	#Hide Transition Background
	color_rect.hide()
	
	#Hide Week Text
	week_text.hide()
	comment.hide()
	animated_sprite_2d.hide()
	
	#Hide NPC Text (Remember Text)
	villager_remember.hide()
	lieutenant_remember.hide()
	social_remember.hide()
	seer_remember.hide()
	diplomat_remember.hide()
	advisor_remember.hide()
	
	villager_pleased.hide()
	lieutenant_respects.hide()
	social_likes.hide()
	seer_appreciates.hide()
	diplomat_happy.hide()
	advisor_approves.hide()
	
	villager_unsatisfied.hide()
	lieutenant_d_respect.hide()
	social_dislikes.hide()
	seer_upset.hide()
	diplomat_angry.hide()
	advisor_disagrees.hide()
	
	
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
	
	advisor_private_talk_started = false
	is_advisor_private_talk = false
	is_second_advisor_private_talk = false
	
	dialogueLines = data.openingDialogue #Opening dialogue is shown first and we store its dialogue into the array
	currentLineIndex = 0 #we start at the beginning of course
	
	isDialogueActive = true #used to control input like our mouse clicks and makes dialogue active
	
	#Check if this NPC has branch dialogues (Does it have green or red dialogue)
	showChoicesAfterDialogue = not data.greenDialogue.is_empty() or not data.redDialogue.is_empty() 
	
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
		advisor_border_is_active = true
	
	#Check if Advisor should appear on the first line
	check_advisor_portrait()
	
	#Play the NPC's neutral audio
	play_npc_audio(currentDialogueData.neutralAudio)
	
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
				
				if is_second_advisor_private_talk == true:
					green_text.text = currentDialogueData.advisorSecondPrivateGreenChoiceText
					red_text.text = currentDialogueData.advisorSecondPrivateRedChoiceText
				
				elif is_advisor_private_talk == true:
					green_text.text = currentDialogueData.advisorPrivateGreenChoiceText
					red_text.text = currentDialogueData.advisorPrivateRedChoiceText
				
				else:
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
		#Or if there's no branch dialogue (EMPTY DATA IN THE INDEX OR LINE)
		#BOTH HAVE TO BE EMPTY (which is why we use AND and () )
		if isBranchDialogue == true or (currentDialogueData.greenDialogue.is_empty() and currentDialogueData.redDialogue.is_empty()): 
			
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
			if currentDialogueData.useNPCPortrait == true and is_advisor_private_talk == false:
				current_npc_animation_player.play("pop_down")
			
			if advisor_portrait_active == true:
				advisor_npc_animation_player.play("pop_down")
			
			#Wait for the NPC Portrait animations to finish
			if currentDialogueData.useNPCPortrait == true and is_advisor_private_talk == false:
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
			
			#Reset Advisor
			advisor_portrait_active = false
			advisor_border_is_active = false
			
			#THIS IS IF THE REGUALR NPC CONVO IS FINISHED (SO AFTER DO THIS)
			
			#Check if this was the Advisor's private conversation
			if is_second_advisor_private_talk == true:
				is_second_advisor_private_talk = false
				is_advisor_private_talk = false
				
				#Tell NPCManager the second private conversation is finished
				advisor_second_private_talk_finished.emit()

			elif is_advisor_private_talk == true:
				is_advisor_private_talk = false
				
				#Tell NPCManager the first private conversation is finished
				advisor_private_talk_finished.emit()
			
			else:
				#Check if this is the Party Ending NPC
				#The first arguement is so we can put this on NPC 7 (So the is_party_ending is enabled for NPC7)
				#The second arguement is for the green button, which makes the boolean true after you press it
				if currentDialogueData.is_this_party_ending == true and party_ending_selected == true:
					await start_party_ending()
					return
				
				#Tell NPCController the regular conversation is finished
				advisor_portrait_active = false
				advisor_border_is_active = false
				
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
			
			if is_second_advisor_private_talk == true:
				green_text.text = currentDialogueData.advisorSecondPrivateGreenChoiceText
				red_text.text = currentDialogueData.advisorSecondPrivateRedChoiceText
			
			elif is_advisor_private_talk == true:
				green_text.text = currentDialogueData.advisorPrivateGreenChoiceText
				red_text.text = currentDialogueData.advisorPrivateRedChoiceText

			else:
				green_text.text = currentDialogueData.greenChoiceText
				red_text.text = currentDialogueData.redChoiceText

			green_text.show()
			red_text.show()


func _on_dialogue_button_selected(choice: String) -> void:
	#Testing
	print("Dialogue Manager received: ", choice)
	
	#Only award points for regular NPC choices
	if is_advisor_private_talk == false and is_second_advisor_private_talk == false:
		if choice == "GREEN" and currentDialogueData.green_choice_gives_points == true:
			GameData.total_points += 5
		
		elif choice == "RED" and currentDialogueData.red_choice_gives_points == true:
			GameData.total_points += 5
		
		print("Total Points: ", GameData.total_points)
	
	#Hide the choice text after a button is selected
	green_text.hide()
	red_text.hide()

	if choice == "GREEN":
		#First check if you have the party ending
		if currentDialogueData.is_this_party_ending == true:
			party_ending_selected = true
		
		if is_second_advisor_private_talk == true:
			play_npc_audio(currentDialogueData.advisorSecondPrivateChoice1Audio)
			playBranchDialogue(currentDialogueData.advisorSecondPrivateGreenDialogue)
		
		elif is_advisor_private_talk == true:
			play_npc_audio(currentDialogueData.advisorPrivateChoice1Audio)
			playBranchDialogue(currentDialogueData.advisorPrivateGreenDialogue)

		else:
			play_npc_audio(currentDialogueData.choice1Audio)
			playBranchDialogue(currentDialogueData.greenDialogue)
		
	elif choice == "RED":
		#So you don't trigger the party ending (it's supposed to be green only
		party_ending_selected = false
		
		
		if is_second_advisor_private_talk == true:
			play_npc_audio(currentDialogueData.advisorSecondPrivateChoice2Audio)
			playBranchDialogue(currentDialogueData.advisorSecondPrivateRedDialogue)
		
		elif is_advisor_private_talk == true:
			play_npc_audio(currentDialogueData.advisorPrivateChoice2Audio)
			playBranchDialogue(currentDialogueData.advisorPrivateRedDialogue)

		else:
			play_npc_audio(currentDialogueData.choice2Audio)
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
			
			#Play Advisor Arrival Audio
			play_npc_audio(currentDialogueData.advisorArrivalAudio)
			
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
			advisor_border_is_active = false
			advisor_border.hide()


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
	elif dialogueLines[currentLineIndex].begins_with("Diplomat"):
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

#Play NPC Audio
func play_npc_audio(audio: AudioStream):
	if audio == null:
		return

	npc_voice.stop()
	npc_voice.stream = audio
	npc_voice.play()

#Start Advisor Private Conversation
func start_advisor_private_talk():
	#Make sure this only happens once
	advisor_private_talk_started = true
	is_advisor_private_talk = true

	#Stop regular dialogue
	isDialogueActive = false
	timer.stop()
	
	#Clear previous dialogue text
	dialogueText.text = ""
	dialogueText.visible_characters = 0
	
	#Show dialogue box again
	dialogueBox.show()

	#Hide choices
	green_button.hide()
	red_button.hide()
	green_text.hide()
	red_text.hide()

	#Show Advisor
	advisor_npc.show()
	advisor_npc_animation_player.play("pop_up")
	advisor_portrait_active = true

	#Wait for animation
	await advisor_npc_animation_player.animation_finished

	#Play Advisor Arrival Audio
	play_npc_audio(currentDialogueData.advisorArrivalAudio)

	#Load Advisor Private Opening Dialogue
	dialogueLines = currentDialogueData.advisorPrivateOpeningDialogue
	currentLineIndex = 0

	if dialogueLines.is_empty():
		print("Advisor private dialogue is empty!")
		return

	#Show first line
	dialogueText.text = dialogueLines[currentLineIndex]
	dialogueText.visible_characters = 0

	#Activate Advisor Border
	advisor_border_is_active = true
	check_speaker()

	#Use Advisor private dialogue settings
	isBranchDialogue = false
	showChoicesAfterDialogue = true
	isDialogueActive = true

	#Play private neutral audio
	play_npc_audio(currentDialogueData.advisorPrivateNeutralAudio)

	#Start typing
	timer.start()


#Start Second Advisor Private Conversation
func start_second_advisor_private_talk():
	#Make sure this only happens once
	advisor_private_talk_started = true
	is_advisor_private_talk = true
	is_second_advisor_private_talk = true

	#Stop regular dialogue
	isDialogueActive = false
	timer.stop()

	#Clear previous dialogue text
	dialogueText.text = ""
	dialogueText.visible_characters = 0

	#Show dialogue box again
	dialogueBox.show()

	#Hide choices
	green_button.hide()
	red_button.hide()
	green_text.hide()
	red_text.hide()

	#Show Advisor
	advisor_npc.show()
	advisor_npc_animation_player.play("pop_up")
	advisor_portrait_active = true

	#Wait for animation
	await advisor_npc_animation_player.animation_finished

	#Load Second Advisor Private Opening Dialogue
	dialogueLines = currentDialogueData.advisorSecondPrivateOpeningDialogue
	currentLineIndex = 0

	if dialogueLines.is_empty():
		print("Second Advisor private dialogue is empty!")
		return

	#Show first line
	dialogueText.text = dialogueLines[currentLineIndex]
	dialogueText.visible_characters = 0

	#Activate Advisor Border
	advisor_border_is_active = true
	check_speaker()

	#Use second private dialogue settings
	isBranchDialogue = false
	showChoicesAfterDialogue = true
	isDialogueActive = true

	#Play second private neutral audio
	play_npc_audio(currentDialogueData.advisorSecondPrivateNeutralAudio)

	#Start typing
	timer.start()


func run_checkpoint(checkpoint_number: int) -> bool:
	#Hide Dialogue Stuff
	dialogueText.text = ""
	dialogueText.visible_characters = 0
	dialogueBox.hide()

	#Show transition elements
	color_rect.show()
	week_text.show()
	comment.show()
	animated_sprite_2d.show()

	#Play both transition animations
	transition_animation.play("fade_in")
	transition_animation_2.play("fade_in")

	#Wait for both animations
	await transition_animation.animation_finished
	await transition_animation_2.animation_finished

	#Wait for 2 seconds
	checkpoint_timer.start()
	await checkpoint_timer.timeout

	#Ending scene to load if the player fails
	var ending_scene = ""

	match checkpoint_number:

		1, 2, 6, 7:
			pass

		3:
			if GameData.total_points < 10:
				ending_scene = "res://scenes/ending_1.tscn"

		4:
			if GameData.total_points < 20:
				ending_scene = "res://scenes/ending_2.tscn"

		5:
			if GameData.total_points < 30:
				ending_scene = "res://scenes/ending_3.tscn"

		8:
			if GameData.total_points >= 30 and GameData.total_points <= 39:
				ending_scene = "res://scenes/ending_4.tscn"

			elif GameData.total_points >= 40 and GameData.total_points <= 49:
				ending_scene = "res://scenes/ending_5.tscn"

			elif GameData.total_points == 50:
				ending_scene = "res://scenes/true_ending.tscn"

	#Check if the player failed
	if ending_scene != "":
		print("Loading ending: ", ending_scene)
		print("Total points: ", GameData.total_points)
	
		var error = get_tree().change_scene_to_file(ending_scene)
	
		if error != OK:
			print("ERROR: Could not load ending scene: ", ending_scene)
		
		return false
	
	#Player passed, so fade out both animations
	transition_animation.play("fade_out")
	transition_animation_2.play("fade_out")
	
	await transition_animation.animation_finished
	await transition_animation_2.animation_finished
	
	#Hide transition elements
	color_rect.hide()
	week_text.hide()
	comment.hide()
	animated_sprite_2d.hide()
	
	return true


func start_party_ending():
	#Clear dialogue
	dialogueText.text = ""
	dialogueText.visible_characters = 0
	dialogueBox.hide()

	#Show transition elements
	color_rect.show()

	#Play transition animations
	transition_animation.play("fade_in")

	await transition_animation.animation_finished

	#Wait for 2 seconds
	checkpoint_timer.start()
	await checkpoint_timer.timeout

	#Load Party Ending
	get_tree().change_scene_to_file("res://scenes/party_ending.tscn")
