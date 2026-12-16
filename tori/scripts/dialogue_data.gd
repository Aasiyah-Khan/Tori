extends Resource #This is a reusable data resource instead of a scene node
class_name DialogueData #Lets other scripts recognize the name DialogueData

#This script will be used to store dialogue for different 
#NPCs so that the DialogueManager can use that dialogue without 
#having to hardcode every NPC's conversations into it.

#WE can edit these in the resource's inspector (the resource id kind of like a node but instead holds resuable data)
@export var openingDialogue: Array[String] #Opening Dialogue so when they first greet you
@export var greenDialogue: Array[String] #This is after you select yes (or green)
@export var redDialogue: Array[String] #This is after you select no (or red)

#THESE NAMES WILL BE CHANGED LATER and we might need to add another dialogue array for the advisor
#But I don't reccomend doing that since it would BE SO MUCH WORK but idm doing it if you guys want me too
#I instead think we can just use the opening dialogue but I'll figure out a way to fix this lol

#NPC Audio
@export var neutralAudio: AudioStream
@export var choice1Audio: AudioStream
@export var choice2Audio: AudioStream
@export var advisorArrivalAudio: AudioStream

#Fix is here lol (THIS SHOWS THE CHOICES)
@export var greenChoiceText: String
@export var redChoiceText: String 

#To make advisor appear or not
@export var useAdvisorPortrait: bool = false
@export var useNPCPortrait: bool = true

#Line where the Advisor appears
@export var advisorAppearsAtLine: int = 0

#To make advisor disappear
@export var advisorDisappearAtLine: int = 0

#Which NPC portrait should appear?
@export var NPCPortrait: int = 0
#0 is npc 1
#1 is npc 2
#2 is npc 3
#3 is npc 4
#4 is npc 5

#Advisor Private Conversation
@export var useAdvisorPrivateTalk: bool = false

@export var advisorPrivateOpeningDialogue: Array[String]
@export var advisorPrivateGreenDialogue: Array[String]
@export var advisorPrivateRedDialogue: Array[String]

@export var advisorPrivateGreenChoiceText: String
@export var advisorPrivateRedChoiceText: String

#Advisor Private Conversation Audio
@export var advisorPrivateNeutralAudio: AudioStream
@export var advisorPrivateChoice1Audio: AudioStream
@export var advisorPrivateChoice2Audio: AudioStream

#Second Advisor Private Conversation
@export var useSecondAdvisorPrivateTalk: bool = false

@export var advisorSecondPrivateOpeningDialogue: Array[String]
@export var advisorSecondPrivateGreenDialogue: Array[String]
@export var advisorSecondPrivateRedDialogue: Array[String]

@export var advisorSecondPrivateGreenChoiceText: String
@export var advisorSecondPrivateRedChoiceText: String

@export var advisorSecondPrivateNeutralAudio: AudioStream
@export var advisorSecondPrivateChoice1Audio: AudioStream
@export var advisorSecondPrivateChoice2Audio: AudioStream


#Choice Points
@export var green_choice_gives_points: bool = false
@export var red_choice_gives_points: bool = false

#Checkpoints
@export var triggers_checkpoint: bool = false
@export_range(1, 8) var checkpoint_number: int = 1

#Party Ending Decision
@export var is_this_party_ending: bool = false
