extends Node3D

#NPCs already inside ToriMain
#npc_list is the name of the array
@export var npc_list: Array[NPCController] #It contains NPCController datatype
#That basically means NPC's that have the npcScript with it since the NPCController class extends off it
#Technically making it a datatype and open to any script or node
#Meaning the info in npcScript is open to all nodes or scripts 
#NPCController is just a 3D Sprite (npc with the npcSprite)

#Player
@export var player: CharacterBody3D

#Current NPC
var current_npc: NPCController #The 3DAnimatedSprite with the npcScript (the datatype is NPCController class but holds different NPC info depending on which is the current NPC)
#Starts at the first NPC

#Next NPC to spawn 
#Integer to organize the NPC Order
var next_npc_index = 0 #Starts with the first NPC

#Checks if this NPC has a second private conversation
var has_second_private_talk = false

#Checkpoint Information
var pending_checkpoint: bool = false
var pending_checkpoint_number: int = 1

#Timer Used to Spawn NPC's
@onready var spawn_timer: Timer = $"../SpawnTimer"

#Reference to Dialogue Manager
@onready var dialogue_manager: CanvasLayer = $"../DialogueManager"

func _ready() -> void:
	
	#Connect the signal to this function
	#Connect to Advisor private conversation
	dialogue_manager.advisor_private_talk_finished.connect(_on_advisor_private_talk_finished)
	
	dialogue_manager.advisor_second_private_talk_finished.connect(_on_advisor_second_private_talk_finished)
	
	#Hide all NPCs when the game starts
	for npc in npc_list:
		npc.hide()
		npc.can_move = false
		npc.is_active = false
	
#Called when the node enters the scene tree for the first time.
func activate_next_npc():
	#Check if there are NPCs remaining
	if next_npc_index >= npc_list.size():
		print("All NPCs finished!")
		return
	
	#Get the next NPC
	current_npc = npc_list[next_npc_index] #WHICH IS 0 AT FIRST
	
	#Connect the finished signal
	#ONLY CONNECTS WHEN SIGNAL IS RECIEVED
	#WHICH IS SENT TO THE FUNCTION ONCE THE DIALOGUE IS FINISHED IN DIALOGUE MANAGER WHICH SENDS
	#dialogue_finished signal to the npcScript
	#which then activates a function that sends a signal to this script
	#that signal holds the current NPC and sends itself to get deleted
	#in the _on_npc_finished function
	current_npc.finished.connect(_on_npc_finished)
	
	#Activate the NPC
	#SINCE THE DATATYPE IS A CLASS (which is in the script of the NPC)
	#We can access the info of the NPC script so we can use the activate_npc() function
	current_npc.activate_npc()
	
	#Move to the next NPC in the list
	next_npc_index += 1

func _on_npc_finished(npc: NPCController):

	#Check if this NPC has private Advisor conversations
	var has_private_talk = npc.dialogue_data.useAdvisorPrivateTalk
	has_second_private_talk = npc.dialogue_data.useSecondAdvisorPrivateTalk

	#Save checkpoint information BEFORE deleting the NPC
	pending_checkpoint = npc.dialogue_data.triggers_checkpoint
	pending_checkpoint_number = npc.dialogue_data.checkpoint_number

	#Delete previous NPC
	npc.queue_free()

	#Start first Advisor private conversation if enabled
	if has_private_talk == true:
		dialogue_manager.start_advisor_private_talk()

	#Start second Advisor private conversation if there is no first one
	elif has_second_private_talk == true:
		dialogue_manager.start_second_advisor_private_talk()

	else:
		finish_npc_sequence()


func _on_spawn_timer_timeout() -> void:
	activate_next_npc() #when the timer is done activate the next npc

#Called when Advisor private conversation finishes
func _on_advisor_private_talk_finished():
	
	if has_second_private_talk == true:
		dialogue_manager.start_second_advisor_private_talk()
	
	else:
		finish_npc_sequence()


#Called when Second Advisor private conversation finishes
func _on_advisor_second_private_talk_finished():
	
	has_second_private_talk = false
	
	finish_npc_sequence()


func finish_npc_sequence():

	#Check if this NPC triggers a checkpoint
	if pending_checkpoint == true:

		#Save the checkpoint number
		var checkpoint_to_run = pending_checkpoint_number

		#Reset checkpoint information
		pending_checkpoint = false

		#Run the checkpoint and wait for the result
		var can_continue = await dialogue_manager.run_checkpoint(checkpoint_to_run)

		#Only spawn the next NPC if the player passed
		if can_continue == true:
			spawn_timer.start()

	else:
		#No checkpoint, continue normally
		spawn_timer.start()
