; =====================================================================
;             SUPER MARIO GAME MADE BY ZEESHAN AZEEM
; =====================================================================

INCLUDE Irvine32.inc
INCLUDE macros.inc

; --- SOUND wali LIBRARY ---
includelib winmm.lib
;---------procedures sound ke leye 
PlaySound PROTO, pszSound:PTR BYTE, hmod:DWORD, fdwSound:DWORD
MakeSound PROTO, pFilename:PTR BYTE, flags:DWORD
;---------Ye wala music ke leye hai
mciSendStringA PROTO, lpstrCommand:PTR BYTE, lpstrReturnString:PTR BYTE, uReturnLength:DWORD, hwndCallback:DWORD

.data
; --- MUSIC ke COMMANDS ---
; 1. Menu Music
cmdOpenMenu     BYTE "open Resources/menuMusic.mp3 type mpegvideo alias bgm", 0
; 2. Level 1 Music
cmdOpenL1       BYTE "open Resources/level_1.mp3 type mpegvideo alias bgm", 0
; 3. Level 2 Music
cmdOpenL2       BYTE "open Resources/level_2.mp3 type mpegvideo alias bgm", 0
; 4. Boss Music
cmdOpenBoss     BYTE "open Resources/boss_fight.mp3 type mpegvideo alias bgm", 0
; Shared Commands
cmdClose        BYTE "close bgm", 0
cmdPlay         BYTE "play bgm repeat", 0

; Music ki IDs
MUSIC_MENU      EQU 0
MUSIC_LEVEL1    EQU 1
MUSIC_LEVEL2    EQU 2
MUSIC_BOSS      EQU 3
MUSIC_STOP      EQU 40
mciCloseMsg     BYTE "close bgm", 0

;--------Ye Music mein istamal hota hai
SND_ASYNC       EQU 1h
SND_FILENAME    EQU 20000h

; =====================================================================
; Game ke saray CONSTANTS :)
; =====================================================================

; --- PHYSICS wali values ---
MAX_VELOCITY    EQU 30
ACCEL_VAL       EQU 15
FRICTION_VAL    EQU 15
MOVE_COST       EQU 30
AIR_ACCEL_VAL   EQU 14
AIR_FRICTION    EQU 3

; --- JUMP ki capacities hai ye ---
JUMP_HOLD_MAX   EQU 12
JUMP_BOOST      EQU -1

; --- GAME CONSTANTS ---
HUD_HEIGHT      EQU 3
LEVEL_WIDTH     EQU 79
TOTAL_PARTS     EQU 6
;----Magnet ki range 
MAGNET_RANGE    EQU 2

; --- BOSS ki Attributes hai ye---
BOSS_MOVE_RANGE   EQU 2
MAX_FIREBALLS     EQU 5
BOSS_TRIGGER_DIST EQU 60
BOSS_FACE_CHAR    EQU 154
BOSS_HAND_CHAR    EQU 203
BOSS_BODY_CHAR    EQU 178
FIRE_CHAR         EQU 174

; --- THEMES jitni bhi hai game mein ---
THEME_SKY       EQU 0
THEME_CAVE      EQU 1
THEME_SECRET    EQU 2
SKY_BG_COLOR    EQU 9
CAVE_BG_COLOR   EQU 0
SECRET_BG_COLOR EQU 0
SECRET_BLOCK_CHAR EQU 219

; --- SCORE CONSTANTS ---
MAX_SCORES      EQU 20      ;max score initially ho
NAME_SIZE       EQU 50      ; Maximum itna size hota name ka

; --- TITLE SCREEN ---
titleFile BYTE "Resources/title_screen.txt", 0
titleBuffer     BYTE 8000 DUP(?)
titleSize       DWORD ?

; =====================================================================
; DATA SECTION: FILE HANDLING & SCORES
; =====================================================================
scoreFilename   BYTE "Resources/score.txt", 0
scoreHandle     DWORD ?
scoreBuffer     BYTE 5000 DUP(0)    ; Buffer input and output ke leye
bytesRead       DWORD ?
bytesWritten    DWORD ?

; Parallel Arrays Sorting sorting ke leye
scoreValues     DWORD MAX_SCORES DUP(0)
playerNames     BYTE MAX_SCORES * NAME_SIZE DUP(0)
entryCount      DWORD 0

; Temp Variables
tempName        BYTE NAME_SIZE DUP(0)
tempScoreStr    BYTE 20 DUP(0)    
playerName      BYTE NAME_SIZE DUP(0)

; Strings
enterNameStr    BYTE "ENTER YOUR NAME: ", 0
highScoreTitle  BYTE "===== TOP 5 HIGH SCORES =====", 0
noScoresMsg     BYTE "No scores recorded yet.", 0
scoreSep        BYTE " - ", 0       
divLine         BYTE "-----------------------------", 0

; =====================================================================
; DATA SECTION: MENU ki sari ASSETS
; =====================================================================
menuArtFile     BYTE "Resources\SuperMarioMenu.txt", 0
menuArtBuffer   BYTE 5000 DUP(?)
decodedArt      BYTE 5000 DUP(?)
menuArtSize     DWORD ?
decodedLen      DWORD ?
mapTable        BYTE 0, 219,187,201,205,188,186,200

menuTitle       BYTE "============== MAIN MENU ==============",0
menuOption1     BYTE " Start New Game             ",0
menuOption2     BYTE " Continue Game              ",0
menuOption3     BYTE " High Scores                ",0
menuOption4     BYTE " Instructions               ",0
menuOption5     BYTE " Exit                       ",0
menuArrow       BYTE " --> ",0
menuBlank       BYTE "     ",0
rollNumberText  BYTE "Roll Number: 24I-0588",0
navInstructions BYTE "Use W/S to navigate | ENTER to select",0
tempMsg         BYTE "Feature coming soon...", 0dh, 0ah, 0
menuFileError1   BYTE "Error: SuperMarioMenu.txt not found.",0

menuSelection   BYTE 0

; Instructions
instFile1       BYTE "Resources/Instructions.txt", 0
instFile2       BYTE "Resources/Instructions2.txt", 0
instFile3       BYTE "Resources/Instructions3.txt", 0
instBuffer      BYTE 5000 DUP(0)
nextMsg         BYTE ">> Press Any Key for Next Page...", 0
returnMsg       BYTE ">> Press Any Key to Return to Menu...", 0
instErrMsg      BYTE "Error: File not found: ", 0

; =====================================================================
; DATA SECTION: GAME ASSETS (yeha ham ne files load ki hai)
; =====================================================================
levelFile1_1    BYTE "Resources/Level1Part1.txt", 0
levelFile1_2    BYTE "Resources/Level1Part2.txt", 0
levelFile1_3    BYTE "Resources/Level1Part3.txt", 0
levelFile2_1    BYTE "Resources/Level2Part1.txt", 0
levelFile2_2    BYTE "Resources/Level2Part2.txt", 0
secretRoomFile  BYTE "Resources/secret_room.txt", 0
gameOverFile    BYTE "Resources/game_over.txt", 0
victoryFile     BYTE "Resources/victory_screen.txt", 0
pauseFile       BYTE "Resources/Pause_screen.txt", 0
levelFile2_3    BYTE "Resources/death_room.txt", 0

; Sound ki files
coinSoundFile   BYTE "Resources/mario_coin_sound.wav", 0
jumpSoundFile   BYTE "Resources/jump_sound.wav", 0

; Buffers jo file ko load kari gi
fileBuffer      BYTE 8000 DUP(?)
pauseBuffer     BYTE 5000 DUP(?)
secretBuffer    BYTE 8000 DUP(?)
gameOverBuffer  BYTE 5000 DUP(?)
victoryBuffer   BYTE 5000 DUP(?)

fileSize        DWORD ?
pauseSize       DWORD ?
secretSize      DWORD ?
gameOverSize    DWORD ?
victorySize     DWORD ?
rowPitch        DWORD ?
secretRowPitch  DWORD ?

; Game State
currentLevel    DWORD 1
currentPart     DWORD 1
globalPart      DWORD 1
levelTheme      BYTE THEME_SKY
currentBgColor  BYTE SKY_BG_COLOR

inSecretRoom    BYTE 0
secretRoomUsed  BYTE 0
savedMarioX     BYTE 0
savedMarioY     BYTE 0
savedGlobalPart DWORD 0
secretSposX     DWORD 0
secretSposY     DWORD 0

row             DWORD ?
col             DWORD ?

; Player & Physics
marioX          BYTE ?
marioY          BYTE ?
inputChar       BYTE ?
prevInputChar   BYTE ?
startX          BYTE 10
startY          BYTE 20
velY            SDWORD 0
gravityTimer    SDWORD 0
isGrounded      BYTE 0
velX            SDWORD 0
accumX          SDWORD 0
isJumping       BYTE 0
jumpHoldTime    DWORD 0
canExtendJump   BYTE 0

; HUD
strMario        BYTE "MARIO",0
strCoinsLabel   BYTE "COINS",0
strWorld        BYTE "WORLD",0
strTime         BYTE "TIME",0
strLives        BYTE "LIVES",0
strWorldVal     BYTE "1-1",0
strX            BYTE "x",0
strSecretRoom   BYTE "SECRET",0

score           DWORD 0
coins           DWORD 0
gameTime        DWORD 400
lives           DWORD 3
frameCounter    DWORD 0

; Magnet
magnetEnabled   BYTE 0
strMagnet       BYTE "MAGNET",0
strOn           BYTE "[ON] ",0
strOff          BYTE "[OFF]",0

; Messages
errFileNotFound BYTE "Error: Level file not found.",0
strGameOver     BYTE "GAME OVER! Press any key...",0
strWinMessage   BYTE "CONGRATULATIONS! YOU WIN! Press any key...",0

; Goombas
MAX_GOOMBAS     EQU 10
GOOMBA_CHAR     EQU 153
goombaX         DWORD MAX_GOOMBAS DUP(0)
goombaY         DWORD MAX_GOOMBAS DUP(0)
goombaPrevX     DWORD MAX_GOOMBAS DUP(0)
goombaPrevY     DWORD MAX_GOOMBAS DUP(0)
goombaDir       SDWORD MAX_GOOMBAS DUP(0)
goombaAlive     BYTE MAX_GOOMBAS DUP(0)
goombaCount     DWORD 0
goombaTimer     DWORD 0

; Boss
bossExists      BYTE 0
bossX           DWORD 0
bossY           DWORD 0
bossStartX      DWORD 0
bossDir         SDWORD -1
bossHealth      DWORD 3
bossAlive       BYTE 0
bossTimer       DWORD 0
bossFireTimer   DWORD 0
bossActivated   BYTE 0

fireballX       DWORD MAX_FIREBALLS DUP(0)
fireballY       DWORD MAX_FIREBALLS DUP(0)
fireballState   BYTE MAX_FIREBALLS DUP(0)
fireballActive  BYTE MAX_FIREBALLS DUP(0)
fireballTimer   DWORD 0

; Data for saving game kis jaga pe
progressFile    BYTE "Resources/progress.txt", 0
progressBuffer  BYTE 200 DUP(0)
progressHandle  DWORD ?
progressBytes   DWORD ?
savedLevel      DWORD 0
savedCoins      DWORD 0
savedScore      DWORD 0
savedTime       DWORD 0
savedLives      DWORD 0
hasSavedGame    BYTE 0
strContinue     BYTE " Continue Game              ",0
strSaveGame     BYTE "[3] Save Game",0
strGameSaved    BYTE "Game Saved! Press any key...",0
strNoSave       BYTE "No saved game found. Press any key...",0

.code

; =================================================
; Hamara entry point MAIN--------------------------------(MAIN)
; =================================================
main PROC

    ; Ye ham ne menu ke Music ke leye kia hai
    mov eax, MUSIC_MENU

    call SwitchMusic
    ;Load karo menu ke arts ko
    call LoadMenuArtFromFile

    ;Menu Art wali file empty hai?
    cmp menuArtSize, 0
    je QuitApp

    ; Art ko decode krne ke leye
    call DecodeMenuArt

     call ShowGameTitle
    ;Menu ka loop
    call MainMenu

QuitApp:
    exit
main ENDP

; =================================================
; MAIN MENU------------------------------------------(Menu)
; =================================================
MainMenu PROC

MenuLoop:
    call ShowTitleScreen
    call HandleMenuInput
    
    movzx eax, menuSelection
    
    cmp eax, 0
    je StartGameLogic      
    cmp eax, 1
    je ContinueGameLogic  
    cmp eax, 2
    je HighScoreLogic      
    cmp eax, 3
    je InstructionLogic   
    cmp eax, 4
    je ExitGameApp         
    
    jmp MenuLoop

; ---------- Handlers ----------
StartGameLogic:
    ; --- User ka name poucho ---
    call InputPlayerName

    mov eax, MUSIC_LEVEL1
    call SwitchMusic

    call PlayGame

    mov eax, MUSIC_MENU
    call SwitchMusic

    jmp MenuLoop

HighScoreLogic:
    call ShowHighScores
    jmp MenuLoop

InstructionLogic:
    call ShowInstructions
    jmp MenuLoop

ExitGameApp:
    ; Stop music and exit cleanly
    INVOKE mciSendStringA, OFFSET mciCloseMsg, 0, 0, 0
    exit

;------------------------(For Continue)
ContinueGameLogic:
    call LoadProgress
    cmp hasSavedGame, 1
    jne NoSavedGameMsg

    ; Load saved values
    mov eax, savedLevel
    mov globalPart, eax
    mov eax, savedCoins
    mov coins, eax
    mov eax, savedScore
    mov score, eax
    mov eax, savedTime
    mov gameTime, eax
    mov eax, savedLives
    mov lives, eax

    ; Copy saved name to playerName
    call CopySavedName

    ; choose music depending on part
    mov eax, MUSIC_LEVEL1
    cmp globalPart, 4
    jl StartContinue
    mov eax, MUSIC_LEVEL2
StartContinue:
    call SwitchMusic
    call ContinueGame
    mov eax, MUSIC_MENU
    call SwitchMusic
    jmp MenuLoop

NoSavedGameMsg:
    call Clrscr
    mov eax, white + (black * 16)
    call SetTextColor
    mov dh, 12
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET strNoSave
    call WriteString
    call ReadChar
    jmp MenuLoop

MainMenu ENDP


; =================================================
; SWITCH BACKGROUND MUSIC
; =================================================
SwitchMusic PROC USES eax edx
    push eax ; eax ke value ko save karo pehle

    ; Sub se pehle music ko roko
    invoke mciSendStringA, OFFSET cmdClose, 0, 0, 0
    ;Thora sa delay dein ge takay aram se music band ho sakay
    mov eax, 50
    call Delay

    pop eax ; restore karo eax ke value ko
    ;Konsa music load krna hai
    cmp eax, MUSIC_MENU
    je LoadMenu
    cmp eax, MUSIC_LEVEL1
    je LoadL1
    cmp eax, MUSIC_LEVEL2
    je LoadL2
    cmp eax, MUSIC_BOSS
    je LoadBoss
    cmp eax, MUSIC_STOP
    je DoneSwitch ; koch nhi play nhi krne ke leye
    jmp DoneSwitch

LoadMenu:
    mov edx, OFFSET cmdOpenMenu
    jmp PlayNow
LoadL1:
    mov edx, OFFSET cmdOpenL1
    jmp PlayNow
LoadL2:
    mov edx, OFFSET cmdOpenL2
    jmp PlayNow
LoadBoss:
    mov edx, OFFSET cmdOpenBoss
    jmp PlayNow

PlayNow:
    ; Music wala file kholo 
    invoke mciSendStringA, edx, 0, 0, 0
    ; Play karo loop mein
    invoke mciSendStringA, OFFSET cmdPlay, 0, 0, 0

DoneSwitch:
    ret
SwitchMusic ENDP

; =================================================
; ROBUST FILE HANDLING & SCORE LOGIC
; Logic: Read karo File ko -> Parse to Arrays -> Add new score jo user ka hai -> Sort karo sub ko -> Write karo Top 5 in file
; =================================================

; --- INPUT PLAYER NAME ---
InputPlayerName PROC
    call Clrscr
    mov eax, white + (black * 16)
    call SetTextColor
    
    mov dh, 10
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET enterNameStr
    call WriteString
    
    ; Read string into buffer
    mov edx, OFFSET playerName
    mov ecx, NAME_SIZE - 1
    call ReadString
    ret
InputPlayerName ENDP

SaveScoreToFile PROC USES eax ebx ecx edx esi edi
; wohi kaam krna hai jo uper bataya hai
    call ReadScoreFile
    call ParseBufferToArrays
    call AddCurrentPlayerToArray
    call SortScoreArrays
    call RebuildBufferFromArrays
    call WriteScoreFile
    
    ret
SaveScoreToFile ENDP

; ---  SHOW HIGH SCORES ---
ShowHighScores PROC USES eax ebx ecx edx esi edi
    call Clrscr
    mov eax, white + (black * 16)
    call SetTextColor
    ; Display Header
    mov dh, 2
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET highScoreTitle
    call WriteString
    mov dh, 3
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET divLine
    call WriteString
    ; Read File Content
    call ReadScoreFile
    cmp bytesRead, 0
    je NoScores
    mov dh, 5       
    mov dl, 25     
    call Gotoxy
    
    mov esi, OFFSET scoreBuffer

DisplayLoop:
    mov al, [esi]
    cmp al, 0       ; End of string?
    je WaitKey
    
    cmp al, 0Ah     ; Line Feed?
    je HandleNewLine
    cmp al, 0Dh     ; Carriage Return?
    je SkipChar     ; Ignore CR, handle on LF
    
    ; Print normal char
    call WriteChar
    jmp NextChar

HandleNewLine:
    inc dh         
    mov dl, 25     
    call Gotoxy
    jmp NextChar

SkipChar:
    
NextChar:
    inc esi
    jmp DisplayLoop

NoScores:
    mov dh, 5
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET noScoresMsg
    call WriteString

WaitKey:
    call WaitMsg
    ret
ShowHighScores ENDP

ReadScoreFile PROC
    ;Buffer ko clear karo
    mov edi, OFFSET scoreBuffer
    mov ecx, SIZEOF scoreBuffer
    mov al, 0
    rep stosb

    mov edx, OFFSET scoreFilename
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je ReadErr
    
    mov scoreHandle, eax
    mov edx, OFFSET scoreBuffer
    mov ecx, SIZEOF scoreBuffer
    call ReadFromFile
    mov bytesRead, eax
    mov eax, scoreHandle
    call CloseFile
    ret
ReadErr:
    mov bytesRead, 0
    ret
ReadScoreFile ENDP

ParseBufferToArrays PROC
    ; Clear Arrays
    mov edi, OFFSET scoreValues
    mov ecx, MAX_SCORES
    mov eax, 0
    rep stosd
    
    mov edi, OFFSET playerNames
    mov ecx, MAX_SCORES * NAME_SIZE
    mov al, 0
    rep stosb
    
    mov entryCount, 0
    mov esi, OFFSET scoreBuffer
    
    cmp bytesRead, 0
    je ParseDone
    
ParseLoop:
    mov eax, entryCount
    cmp eax, MAX_SCORES
    jge ParseDone
    
    mov al, [esi]
    cmp al, 0
    je ParseDone
    
    ; Extract karo Name ko
    mov ebx, entryCount
    imul ebx, NAME_SIZE
    lea edi, [playerNames + ebx] ; Dest for Name
    
NameLoop:
    mov al, [esi]
    cmp al, 0
    je ParseDone
    cmp al, 0Dh ; CR
    je SkipLine
    cmp al, 0Ah ; LF
    je SkipLine
    
    ; Check for " - "
    cmp al, ' '
    jne NotDash
    cmp byte ptr [esi+1], '-'
    jne NotDash
    cmp byte ptr [esi+2], ' '
    jne NotDash
    
    ; Found separator
    add esi, 3 ; Skip " - "
    jmp ScorePart
    
NotDash:
    mov [edi], al
    inc esi
    inc edi
    jmp NameLoop
    
ScorePart:
    ; 2. Extract Score (String -> Int)
    mov eax, 0 ; Result
    
ScoreCharLoop:
    mov bl, [esi]
    cmp bl, '0'
    jb ScoreEnd
    cmp bl, '9'
    ja ScoreEnd
    
    sub bl, '0'
    movzx edx, bl
    imul eax, 10
    add eax, edx
    inc esi
    jmp ScoreCharLoop
    
ScoreEnd:
    ; Store Score
    mov ebx, entryCount
    mov [scoreValues + ebx*4], eax
    inc entryCount
    
    ; Skip to next line
SkipLine:
    mov al, [esi]
    cmp al, 0
    je ParseDone
    cmp al, 0Ah ; LF
    je NextLineFound
    inc esi
    jmp SkipLine
NextLineFound:
    inc esi ; Skip the LF
    jmp ParseLoop
    
ParseDone:
    ret
ParseBufferToArrays ENDP

; --- HELPER: ADD CURRENT PLAYER ---
AddCurrentPlayerToArray PROC
    mov eax, entryCount
    cmp eax, MAX_SCORES
    jge ArrayFull
    
    ; Add Score
    mov ebx, entryCount
    mov eax, score
    mov [scoreValues + ebx*4], eax
    
    ; Add Name
    mov ebx, entryCount
    imul ebx, NAME_SIZE
    lea edi, [playerNames + ebx]
    mov esi, OFFSET playerName
    mov ecx, NAME_SIZE
    cld
    rep movsb
    
    inc entryCount
ArrayFull:
    ret
AddCurrentPlayerToArray ENDP

; --- HELPER: SORT ARRAYS (BUBBLE SORT DESC) ---
SortScoreArrays PROC
    mov ecx, entryCount
    dec ecx
    cmp ecx, 0
    jle SortDone
    
OuterL:
    push ecx
    mov esi, 0 ; Index
    
InnerL:
    ; Compare score[esi] vs score[esi+1]
    mov eax, [scoreValues + esi*4]
    mov ebx, [scoreValues +  esi*4 + 4]

    cmp eax, ebx
    jge NoSwap ; Descending
    
    ; Swap Scores
    mov [scoreValues + esi*4], ebx
    mov [scoreValues + esi*4 + 4], eax
    
    ; Swap Names (Block Copy)
    push esi
    push ecx
    
    ; Calc addresses
    mov eax, esi
    imul eax, NAME_SIZE
    lea edi, [playerNames + eax] ; Name 1
    
    mov ebx, esi
    inc ebx
    imul ebx, NAME_SIZE
    lea esi, [playerNames + ebx] ; Name 2 (Source)
    
    ; Swap using temp buffer
    ; Copy Name1 -> Temp
    push esi
    push edi
    mov esi, edi ; Source = Name1
    mov edi, OFFSET tempName
    mov ecx, NAME_SIZE
    rep movsb
    pop edi
    pop esi
    
    ; Copy Name2 -> Name1
    push esi
    push edi
    mov ecx, NAME_SIZE
    rep movsb ; ESI (Name2) -> EDI (Name1)
    pop edi
    pop esi
    
    ; Copy Temp -> Name2
    ; EDI now points to Name1 end, need Name2 address in EDI
    mov edi, esi ; Dest = Name2
    mov esi, OFFSET tempName
    mov ecx, NAME_SIZE
    rep movsb
    
    pop ecx
    pop esi
    
NoSwap:
    inc esi
    loop InnerL
    
    pop ecx
    loop OuterL
    
SortDone:
    ret
SortScoreArrays ENDP

RebuildBufferFromArrays PROC
    ; Clear Buffer
    mov edi, OFFSET scoreBuffer
    mov ecx, SIZEOF scoreBuffer
    mov al, 0
    rep stosb
    
    mov edi, OFFSET scoreBuffer
    
    ; Limit to Top 5
    mov ecx, entryCount
    cmp ecx, 5
    jle CountOK
    mov ecx, 5
CountOK:
    cmp ecx, 0
    je RebuildDone
    
    mov ebx, 0 ; Index
    
RebuildLoop:
    push ecx
    
    ; 1. Copy Name
    push ebx
    imul ebx, NAME_SIZE
    lea esi, [playerNames + ebx]
    pop ebx
    
    ; Copy name string
NameCopy:
    mov al, [esi]
    cmp al, 0
    je NameDone
    mov [edi], al
    inc esi
    inc edi
    jmp NameCopy
NameDone:

    ; 2. Separator " - "
    mov al, ' '
    mov [edi], al
    inc edi
    mov al, '-'
    mov [edi], al
    inc edi
    mov al, ' '
    mov [edi], al
    inc edi
    
    ; 3. Score
    mov eax, [scoreValues + ebx*4]
    call IntToString ; Converts EAX to string at EDI
    
    ; 4. Newline
    mov al, 0Dh
    mov [edi], al
    inc edi
    mov al, 0Ah
    mov [edi], al
    inc edi
    
    inc ebx
    pop ecx
    loop RebuildLoop
    
RebuildDone:
    ; Calc bytesWritten for writing
    mov eax, edi
    sub eax, OFFSET scoreBuffer
    mov bytesWritten, eax
    ret
RebuildBufferFromArrays ENDP

; --- HELPER: INT TO STRING AT EDI ---
IntToString PROC USES ebx ecx edx esi
    mov ecx, 0
    mov ebx, 10
    
    cmp eax, 0
    jne DivLoop
    mov byte ptr [edi], '0'
    inc edi
    jmp IntDone
    
DivLoop:
    xor edx, edx
    div ebx
    push edx
    inc ecx
    cmp eax, 0
    jne DivLoop
    
PopLoop:
    pop eax
    add al, '0'
    mov [edi], al
    inc edi
    loop PopLoop
    
IntDone:
    ret
IntToString ENDP

; --- HELPER: WRITE FILE ---
WriteScoreFile PROC
    mov edx, OFFSET scoreFilename
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je WriteErr
    
    mov scoreHandle, eax
    mov edx, OFFSET scoreBuffer
    mov ecx, bytesWritten
    call WriteToFile
    mov eax, scoreHandle
    call CloseFile
    ret
WriteErr:
    ret
WriteScoreFile ENDP

; =================================================
; GAME LOGIC (Formerly Main Game Loop)
; =================================================
PlayGame PROC
    call Clrscr
    
    ; Load assets if not already loaded
    cmp pauseSize, 0
    jne AssetsReady
    
    ; Load pause menu
    mov edx, OFFSET pauseFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je AssetsReady
    mov ebx, eax
    mov edx, OFFSET pauseBuffer
    mov ecx, SIZEOF pauseBuffer
    call ReadFromFile
    mov pauseSize, eax
    mov eax, ebx
    call CloseFile

    ; Load screens
    mov edx, OFFSET gameOverFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je SkipGO
    mov ebx, eax
    mov edx, OFFSET gameOverBuffer
    mov ecx, SIZEOF gameOverBuffer
    call ReadFromFile
    mov gameOverSize, eax
    mov eax, ebx
    call CloseFile
SkipGO:
    mov edx, OFFSET victoryFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je SkipVic
    mov ebx, eax
    mov edx, OFFSET victoryBuffer
    mov ecx, SIZEOF victoryBuffer
    call ReadFromFile
    mov victorySize, eax
    mov eax, ebx
    call CloseFile
SkipVic:
    mov edx, OFFSET secretRoomFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je SkipSec
    mov ebx, eax
    mov edx, OFFSET secretBuffer
    mov ecx, SIZEOF secretBuffer
    call ReadFromFile
    mov secretSize, eax
    mov eax, ebx
    call CloseFile
    call CalcSecretPitch
SkipSec:

AssetsReady:
    ; RESET GAME STATE FOR NEW GAME
    mov currentLevel, 1
    mov currentPart, 1
    mov globalPart, 1
    mov levelTheme, THEME_SKY
    mov currentBgColor, SKY_BG_COLOR
    
    mov score, 0
    mov coins, 0
    mov lives, 3
    mov gameTime, 400
    
    mov inSecretRoom, 0
    mov secretRoomUsed, 0
    mov isJumping, 0
    mov canExtendJump, 0
    mov magnetEnabled, 0

    call LoadCurrentLevel
    cmp eax, 0
    je GameFileError
    
    call DrawFullMap

; --- ACTUAL GAME LOOP ---
RealGameLoop:
    call UpdateGameTimer
    call UpdateHUD
    call UpdateMagnetDisplay

    ; Check transitions/victory
    call CheckSpecialTiles
    
    ; Check Lava
    cmp inSecretRoom, 1
    je SkipLava
    call CheckLavaCollision
SkipLava:

    ; Magnet
    cmp magnetEnabled, 1
    jne SkipMag
    call ApplyMagnetEffect
SkipMag:

    ; Boss Logic
    cmp inSecretRoom, 1
    je SkipBossUpd
    cmp bossAlive, 1
    jne SkipBossUpd
    call CheckBossActivation
    call UpdateBoss
    call UpdateFireballs
    call CheckFireballCollision
SkipBossUpd:

    ; Draw Mario
    mov dl, marioX
    mov dh, marioY
    call Gotoxy
    mov eax, blue
    shl eax, 4
    add eax, 12
    call SetTextColor
    mov al, 'M'
    call WriteChar

    ; Delay
    mov eax, 33
    call Delay

    ; Input
    mov al, inputChar
    mov prevInputChar, al
    mov inputChar, 0
    call ReadKey
    jz NoKey
    mov inputChar, al
NoKey:
    ; Magnet Toggle
    cmp inputChar, 'm'
    je ToggleM
    cmp inputChar, 'M'
    je ToggleM
    jmp PhysicsStep
ToggleM:
    xor magnetEnabled, 1

PhysicsStep:
    ; Erase Mario
    mov dl, marioX
    mov dh, marioY
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar

    call UpdatePhysics
    
    ; Goombas
    cmp inSecretRoom, 1
    je SkipGoomba
    call UpdateGoombas
    call CheckGoombaCollision
SkipGoomba:

    ; Boss Collision
    cmp inSecretRoom, 1
    je SkipBossCol
    cmp bossAlive, 1
    jne SkipBossCol
    call CheckBossCollision
SkipBossCol:

    ; Check for Lives (Exit Condition)
    cmp lives, 0
    je ReturnToMenu

    jmp RealGameLoop

GameFileError:
    mov edx, OFFSET errFileNotFound
    call WriteString
    call ReadChar
    ret

ReturnToMenu:
    ; Game Over or Win logic has handled the screen showing.
    ; Now we just return to the main menu loop.
    ret
PlayGame ENDP

; =================================================
; SOUND WRAPPER
; =================================================
MakeSound PROC USES eax, pFilename:PTR BYTE, flags:DWORD
    ; Explicitly stop any currently playing sound (NULL)
    ; This ensures the new sound starts immediately without delay
    INVOKE PlaySound, 0, 0, 0

    mov eax, flags
    or eax, SND_FILENAME
    INVOKE PlaySound, pFilename, 0, eax
    ret
MakeSound ENDP

; =================================================
; GAME OVER / VICTORY (Modified to return)
; =================================================
ShowGameOverScreen PROC USES eax ebx ecx edx esi
    call Clrscr
    cmp gameOverSize, 0
    je SGO_Simple
    
    mov esi, OFFSET gameOverBuffer
    mov ecx, gameOverSize
    mov dword ptr row, 0
    mov dword ptr col, 0

SGO_Loop:
    cmp ecx, 0
    je SGO_Wait
    mov al, [esi]
    cmp al, 0Dh
    je SGO_SkipCR
    cmp al, 0Ah
    je SGO_NewLine

    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov dl, byte ptr col
    mov dh, byte ptr row
    call Gotoxy
    mov al, [esi]
    call WriteChar
    inc dword ptr col
    jmp SGO_Next

SGO_NewLine:
    inc dword ptr row
    mov dword ptr col, 0
    jmp SGO_Next
SGO_SkipCR:
    inc esi
    dec ecx
    jmp SGO_Loop
SGO_Next:
    inc esi
    dec ecx
    jmp SGO_Loop

SGO_Simple:
    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov dh, 12
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET strGameOver
    call WriteString

SGO_Wait:
    call ReadChar
    
    ; --- SAVE SCORE ON GAME OVER ---
    call SaveScoreToFile
    
    mov lives, 0 
    ret
ShowGameOverScreen ENDP

ShowVictoryScreen PROC USES eax ebx ecx edx esi
    call Clrscr
    cmp victorySize, 0
    je SVS_Simple
    
    mov esi, OFFSET victoryBuffer
    mov ecx, victorySize
    mov dword ptr row, 0
    mov dword ptr col, 0

SVS_Loop:
    cmp ecx, 0
    je SVS_Wait
    mov al, [esi]
    cmp al, 0Dh
    je SVS_SkipCR
    cmp al, 0Ah
    je SVS_NewLine

    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov dl, byte ptr col
    mov dh, byte ptr row
    call Gotoxy
    mov al, [esi]
    call WriteChar
    inc dword ptr col
    jmp SVS_Next

SVS_NewLine:
    inc dword ptr row
    mov dword ptr col, 0
    jmp SVS_Next
SVS_SkipCR:
    inc esi
    dec ecx
    jmp SVS_Loop
SVS_Next:
    inc esi
    dec ecx
    jmp SVS_Loop

SVS_Simple:
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov dh, 12
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET strWinMessage
    call WriteString

SVS_Wait:
    call ReadChar
    
    ; --- SAVE SCORE ON VICTORY ---
    call SaveScoreToFile
    
    mov lives, 0 ; Force exit to menu
    ret
ShowVictoryScreen ENDP

; =================================================
; PHYSICS (Jump Sound Added)
; =================================================
UpdatePhysics PROC
    cmp inputChar, 'p'
    je DoPause
    cmp inputChar, 'P'
    je DoPause
    cmp inputChar, 27
    je QuitPhysics

    ; Horizontal Input
    cmp inputChar, 'a'
    je ProcessLeft
    cmp inputChar, 'A'
    je ProcessLeft
    cmp inputChar, 'd'
    je ProcessRight
    cmp inputChar, 'D'
    je ProcessRight
    jmp ApplyFrictionPhase

ProcessLeft:
    cmp isGrounded, 1
    jne ProcessLeftAir
    mov eax, velX
    sub eax, ACCEL_VAL
    mov velX, eax
    jmp ClampVelocityLeft
ProcessLeftAir:
    mov eax, velX
    sub eax, AIR_ACCEL_VAL
    mov velX, eax
ClampVelocityLeft:
    mov ebx, MAX_VELOCITY
    neg ebx
    cmp velX, ebx
    jge CheckJumpInput
    mov velX, ebx
    jmp CheckJumpInput

ProcessRight:
    cmp isGrounded, 1
    jne ProcessRightAir
    mov eax, velX
    add eax, ACCEL_VAL
    mov velX, eax
    jmp ClampVelocityRight
ProcessRightAir:
    mov eax, velX
    add eax, AIR_ACCEL_VAL
    mov velX, eax
ClampVelocityRight:
    mov ebx, MAX_VELOCITY
    cmp velX, ebx
    jle CheckJumpInput
    mov velX, ebx
    jmp CheckJumpInput

ApplyFrictionPhase:
    cmp isGrounded, 1
    jne ApplyAirFriction
    cmp velX, 0
    je CheckJumpInput
    jg GroundFrictionLeft
    jl GroundFrictionRight
GroundFrictionLeft:
    mov eax, velX
    sub eax, FRICTION_VAL
    mov velX, eax
    cmp velX, 0
    jge CheckJumpInput
    mov velX, 0
    jmp CheckJumpInput
GroundFrictionRight:
    mov eax, velX
    add eax, FRICTION_VAL
    mov velX, eax
    cmp velX, 0
    jle CheckJumpInput
    mov velX, 0
    jmp CheckJumpInput

ApplyAirFriction:
    cmp velX, 0
    je CheckJumpInput
    jg AirFrictionLeft
    jl AirFrictionRight
AirFrictionLeft:
    mov eax, velX
    sub eax, AIR_FRICTION
    mov velX, eax
    cmp velX, 0
    jge CheckJumpInput
    mov velX, 0
    jmp CheckJumpInput
AirFrictionRight:
    mov eax, velX
    add eax, AIR_FRICTION
    mov velX, eax
    cmp velX, 0
    jle CheckJumpInput
    mov velX, 0
    jmp CheckJumpInput

CheckJumpInput:
    cmp inputChar, 'w'
    je JumpPressed
    cmp inputChar, 'W'
    je JumpPressed
    mov canExtendJump, 0
    jmp MoveCalculation

JumpPressed:
    cmp isGrounded, 1
    jne CheckJumpExtend
    
    ; --- PLAY JUMP SOUND ---
    INVOKE MakeSound, OFFSET jumpSoundFile, SND_ASYNC

    mov velY, -1
    mov gravityTimer, -4
    mov isGrounded, 0
    mov isJumping, 1
    mov jumpHoldTime, 0
    mov canExtendJump, 1
    jmp MoveCalculation

CheckJumpExtend:
    cmp canExtendJump, 1
    jne MoveCalculation
    cmp isJumping, 1
    jne MoveCalculation
    mov eax, jumpHoldTime
    cmp eax, JUMP_HOLD_MAX
    jge EndJumpExtend
    inc jumpHoldTime
    cmp velY, 0
    jge EndJumpExtend
    mov gravityTimer, -2
    jmp MoveCalculation
EndJumpExtend:
    mov canExtendJump, 0
    jmp MoveCalculation

DoPause:
    call ShowPauseMenu
    mov inputChar, 0
    ret

MoveCalculation:
    mov eax, velX
    add accumX, eax

CheckMoveRight:
    mov ebx, MOVE_COST
    cmp accumX, ebx
    jl CheckMoveLeft
    movzx eax, marioX
    inc eax
    movzx ebx, marioY
    
    cmp inSecretRoom, 1
    je CMR_Secret
    call CheckCollision
    jmp CMR_Check
CMR_Secret:
    call CheckCollisionSecret
CMR_Check:
    cmp al, ' '
    je DoMoveRight
    cmp al, 'o'
    je CollectCoinR
    cmp al, 'F'
    je DoMoveRight
    cmp al, 'S'
    je DoMoveRight
    cmp al, 'R'
    je DoMoveRight
    cmp al, 'D'
    je DoMoveRight
    cmp al, '5'
    je HitWallRight
    jmp HitWallRight

CollectCoinR:
    call RemoveCoinWithSound
    inc coins
    add score, 100
DoMoveRight:
    mov al, marioX
    inc al
    mov marioX, al
    sub accumX, MOVE_COST
    jmp CheckMoveRight

HitWallRight:
    mov velX, 0
    mov accumX, 0
    jmp ApplyGravityLogic

CheckMoveLeft:
    mov ebx, MOVE_COST
    neg ebx
    cmp accumX, ebx
    jg ApplyGravityLogic
    movzx eax, marioX
    dec eax
    movzx ebx, marioY
    cmp inSecretRoom, 1
    je CML_Secret
    call CheckCollision
    jmp CML_Check
CML_Secret:
    call CheckCollisionSecret
CML_Check:
    cmp al, ' '
    je DoMoveLeft
    cmp al, 'o'
    je CollectCoinL
    cmp al, 'S'
    je DoMoveLeft
    cmp al, 'D'
    je DoMoveLeft
    cmp al, 'R'
    je DoMoveLeft
    cmp al, '5'
    je HitWallLeft
    jmp HitWallLeft

CollectCoinL:
    call RemoveCoinWithSound
    inc coins
    add score, 100
DoMoveLeft:
    mov al, marioX
    dec al
    mov marioX, al
    add accumX, MOVE_COST
    jmp CheckMoveLeft

HitWallLeft:
    mov velX, 0
    mov accumX, 0
    jmp ApplyGravityLogic

ApplyGravityLogic:
    mov eax, gravityTimer
    inc eax
    mov gravityTimer, eax
    cmp gravityTimer, 3
    jl ApplyVerticalMove
    mov gravityTimer, 0
    mov eax, velY
    inc eax
    mov velY, eax
    cmp velY, 1
    jle ApplyVerticalMove
    mov velY, 1

ApplyVerticalMove:
    cmp velY, -1
    je MoveUp
    cmp velY, 1
    je MoveDown
    jmp EndPhysics

MoveUp:
    movzx eax, marioX
    movzx ebx, marioY
    dec ebx
    cmp inSecretRoom, 1
    je MU_Secret
    call CheckCollision
    jmp MU_Check
MU_Secret:
    call CheckCollisionSecret
MU_Check:
    cmp al, ' '
    je DoMoveUp
    cmp al, 'o'
    je CollectCoinU
    cmp al, 'D'
    je DoMoveUp
    cmp al, 'R'
    je DoMoveUp
    cmp al, 'S'
    je DoMoveUp
    jmp HitCeiling

CollectCoinU:
    call RemoveCoinWithSound
    inc coins
    add score, 100
DoMoveUp:
    mov al, marioY
    dec al
    mov marioY, al
    jmp EndPhysics

HitCeiling:
    mov velY, 0
    mov canExtendJump, 0
    jmp EndPhysics

MoveDown:
    movzx eax, marioX
    movzx ebx, marioY
    inc ebx
    cmp inSecretRoom, 1
    je MD_Secret
    call CheckCollision
    jmp MD_Check
MD_Secret:
    call CheckCollisionSecret
MD_Check:
    cmp al, ' '
    je DoMoveDown
    cmp al, 'o'
    je CollectCoinD
    cmp al, 'S'
    je DoMoveDown
    cmp al, '5'
    je DoMoveDown
    cmp al, 'D'
    je DoMoveDown
    cmp al, 'R'
    je DoMoveDown
    jmp HitFloor

CollectCoinD:
    call RemoveCoinWithSound
    inc coins
    add score, 100
DoMoveDown:
    mov al, marioY
    inc al
    mov marioY, al
    mov isGrounded, 0

    ; Stomp Logic
    cmp inSecretRoom, 1
    je NoStomp
    push ecx
    mov esi, 0
    mov ecx, goombaCount
    cmp ecx, 0
    je NoStompPop
StompLoop:
    cmp byte ptr goombaAlive[esi], 1
    jne SL_Next
    movzx eax, marioY
    cmp eax, DWORD PTR goombaY[esi*4]
    jne SL_Next
    movzx eax, marioX
    mov ebx, DWORD PTR goombaX[esi*4]
    sub eax, ebx
    ; Yaha we decide hitbox of Goomba
    cmp eax, -1
    jl SL_Next
    cmp eax, 1
    jg SL_Next
    
    ; Stomped!
    mov byte ptr goombaAlive[esi], 0
    add score, 100
    mov dl, byte ptr DWORD PTR goombaX[esi*4]
    mov dh, byte ptr DWORD PTR goombaY[esi*4]
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov velY, -1
    mov gravityTimer, 0
    mov isGrounded, 0
    jmp NoStompPop
SL_Next:
    inc esi
    dec ecx
    jnz StompLoop
NoStompPop:
    pop ecx
NoStomp:
    jmp EndPhysics

HitFloor:
    mov isGrounded, 1
    mov velY, 0
    mov gravityTimer, 0
    mov isJumping, 0
    mov canExtendJump, 0

EndPhysics:
    ret

QuitPhysics:
    mov lives, 0 ; Quit to Menu
    ret
UpdatePhysics ENDP

; =================================================
; REMOVE COIN (WITH SOUND)
; =================================================
RemoveCoinWithSound PROC USES esi ecx
    sub ebx, HUD_HEIGHT
    mov ecx, eax
    mov eax, ebx
    cmp inSecretRoom, 1
    je RCWS_Secret
    imul eax, rowPitch
    add eax, ecx
    mov esi, OFFSET fileBuffer
    jmp RCWS_Remove
RCWS_Secret:
    imul eax, secretRowPitch
    add eax, ecx
    mov esi, OFFSET secretBuffer
RCWS_Remove:
    mov byte ptr [esi + eax], ' '
    
    ; --- PLAY COIN SOUND ---
    INVOKE MakeSound, OFFSET coinSoundFile, SND_ASYNC
    
    ret
RemoveCoinWithSound ENDP

; =================================================
; MENU HELPERS-----------------------------------------(SUPER MARIO ART)(Extract from file)
; =================================================
LoadMenuArtFromFile PROC
;   file ko open krne ke leye *
    mov edx, OFFSET menuArtFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je MenuFileError
    ;File se read karo *
    mov ebx, eax
    mov edx, OFFSET menuArtBuffer
    mov ecx, 5000
    call ReadFromFile
    ;buffer ke size ko store kro aur file close krdo *
    mov menuArtSize, eax
    mov eax, ebx
    call CloseFile
    ret
    ;Error handling
MenuFileError:
    mov edx, OFFSET menuFileError1
    call WriteString
    mov menuArtSize, 0
    ret
LoadMenuArtFromFile ENDP
;-------------------------------(SUPER MARIO ART)(TITLE KE FILE KO ASCII assign kerne ke leye)
DecodeMenuArt PROC
    mov esi, OFFSET menuArtBuffer
    mov edi, OFFSET decodedArt
    mov ecx, menuArtSize
    xor edx, edx

DecLoop:
    cmp ecx, 0
    je FinDec
    mov al, byte ptr [esi]
    
    ; Newline ko handle krne ke leye
    cmp al, 10
    je StChar
    cmp al, 13
    je SkChar

    ; "@" ko handle krne ke lyee
    cmp al, '@'
    je MakeCopyright

    ; Number Ko handle krne ke leye
    cmp al, '0'
    jb CheckLetters     
    cmp al, '7'
    ja CheckLetters     
    
    sub al, '0'
    movzx ebx, al
    mov al, mapTable[ebx]
    jmp StChar

    ; ---------------------------------------------------------
    ; bROS ko print krwane ke leye
CheckLetters:
    cmp al, '('
    je okay
    cmp al, ')'
    je okay
    ; Check for A-Z
    cmp al, 'A'
    jb NotDig       
    cmp al, 'Z'
    ja NotDig    
okay:
    jmp StChar    
    ; ---------------------------------------------------------
MakeCopyright:
    mov al, 169 
    jmp StChar
NotDig:
    cmp al, ' '
    je StChar
    jmp SkChar
StChar:
    mov [edi], al
    inc edi
    inc edx
    jmp Nxt
SkChar:
    jmp Nxt
Nxt:
    inc esi
    dec ecx
    jmp DecLoop
FinDec:
    mov decodedLen, edx
    ret
DecodeMenuArt ENDP
;--------------------------------(SUPER MARIO KO SCREEN pe show krne ke leye)(just writes the buffer)
ShowTitleScreen PROC
    call Clrscr
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov esi, OFFSET decodedArt
    mov ecx, decodedLen
    mov dh, 2
    mov dl, 8
    call Gotoxy
PrtLoop:
    cmp ecx, 0
    je TiDone
    mov al, byte ptr [esi]
    cmp al, 10
    jne NotNewL
    inc dh
    mov dl, 8
    call Gotoxy
    jmp Cont
NotNewL:
    movzx eax, al
    call WriteChar
    inc dl
Cont:
    inc esi
    dec ecx
    jmp PrtLoop
TiDone:
    call DrawMenuOptions
    ret
ShowTitleScreen ENDP

DrawMenuOptions PROC
    mov eax, cyan + (black * 16)
    call SetTextColor
    mov dh, 10
    mov dl, 22
    call Gotoxy
    mov al, 201
    call WriteChar
    mov ecx, 33
DTB:
    mov al, 205
    call WriteChar
    dec ecx
    jnz DTB
    mov al, 187
    call WriteChar

    mov bl, 0
DOPL:
    mov dh, 11
    add dh, bl
    mov dl, 22
    call Gotoxy
    mov eax, cyan + (black * 16)
    call SetTextColor
    mov al, 186
    call WriteChar
    mov al, bl
    cmp al, menuSelection
    jne NotSel
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET menuArrow
    call WriteString
    jmp DrOpt
NotSel:
    mov eax, white + (black * 16)
    call SetTextColor
    mov edx, OFFSET menuBlank
    call WriteString
DrOpt:
    cmp bl, 0
    je O1
    cmp bl, 1
    je O2
    cmp bl, 2
    je O3
    cmp bl, 3
    je O4
    cmp bl, 4
    je O5
    jmp FinLn

O1: mov edx, OFFSET menuOption1
    jmp PrOpt
O2: mov edx, OFFSET menuOption2
    jmp PrOpt
O3: mov edx, OFFSET menuOption3
    jmp PrOpt
O4: mov edx, OFFSET menuOption4
    jmp PrOpt
O5: mov edx, OFFSET menuOption5
    jmp PrOpt

PrOpt:
    call WriteString
FinLn:
    ; FIX: Set cursor to exact column 56 for right border
    mov dh, 11
    add dh, bl
    mov dl, 56
    call Gotoxy
    mov eax, cyan + (black * 16)
    call SetTextColor
    mov al, 186
    call WriteChar
    inc bl
    cmp bl, 5
    jl DOPL

    mov dh, 16
    mov dl, 22
    call Gotoxy
    mov al, 200
    call WriteChar
    mov ecx, 33
DBB:
    mov al, 205
    call WriteChar
    dec ecx
    jnz DBB
    mov al, 188
    call WriteChar

    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov dh, 17
    mov dl, 28
    call Gotoxy
    mov edx, OFFSET rollNumberText
    call WriteString
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov dh, 19
    mov dl, 15
    call Gotoxy
    mov edx, OFFSET navInstructions
    call WriteString
    ret
DrawMenuOptions ENDP

HandleMenuInput PROC
InLoop:
    call ReadChar
    cmp al, 'w'
    je MUp
    cmp al, 'W'
    je MUp
    cmp al, 's'
    je MDown
    cmp al, 'S'
    je MDown
    cmp al, 13
    je SelMade
    cmp al, 0
    jne InLoop
    cmp ah, 48h
    je MUp
    cmp ah, 50h
    je MDown
    jmp InLoop
MUp:
    cmp menuSelection, 0
    je InLoop
    dec menuSelection
    call ShowTitleScreen
    jmp InLoop
MDown:
    cmp menuSelection, 4
    je InLoop
    inc menuSelection
    call ShowTitleScreen
    jmp InLoop
SelMade:
    ret
HandleMenuInput ENDP

ShowInstructions PROC
    mov eax, white + (black * 16)
    call SetTextColor
    call Clrscr
    mov edx, OFFSET instFile1
    mov esi, OFFSET nextMsg
    call LoadAndShowPage
    call FlushKeys
    call ReadChar
    call Clrscr
    mov edx, OFFSET instFile2
    mov esi, OFFSET nextMsg
    call LoadAndShowPage
    call FlushKeys
    call ReadChar
    call Clrscr
    mov edx, OFFSET instFile3
    mov esi, OFFSET returnMsg
    call LoadAndShowPage
    call FlushKeys
    call ReadChar
    call Clrscr
    ret
ShowInstructions ENDP

LoadAndShowPage PROC
    push edx
    push esi
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je IPErr
    mov ebx, eax
    mov edx, OFFSET instBuffer
    mov ecx, SIZEOF instBuffer
    call ReadFromFile
    mov instBuffer[eax], 0
    mov eax, ebx
    call CloseFile

    mov eax, white + (green * 16)
    call SetTextColor
    mov dh, 3
    mov dl, 20
    mov edi, OFFSET instBuffer
PLO:
    mov al, [edi]
    cmp al, 0
    je PFS
    call Gotoxy
PLI:
    mov al, [edi]
    cmp al, 0
    je PFS
    cmp al, 13
    je HNL
    cmp al, 10
    je HNL
    call WriteChar
    inc edi
    jmp PLI
HNL:
    mov al, [edi]
    cmp al, 13
    jne CLF
    inc edi
CLF:
    mov al, [edi]
    cmp al, 10
    jne NR
    inc edi
NR:
    inc dh
    jmp PLO
PFS:
    pop esi
    pop edx
    mov eax, white + (black * 16)
    call SetTextColor
    mov dh, 23
    mov dl, 20
    call Gotoxy
    mov edx, esi
    call WriteString
    ret
IPErr:
    mov eax, white + (black * 16)
    call SetTextColor
    mov edx, OFFSET instErrMsg
    call WriteString
    pop esi
    pop edx
    call WriteString
    ret
LoadAndShowPage ENDP

FlushKeys PROC
    mov eax, 50
    call Delay
FL:
    call ReadKey
    jz BE
    jmp FL
BE:
    ret
FlushKeys ENDP

; =====================================================================
; REST OF GAME HELPERS
; =====================================================================

CalcSecretPitch PROC USES eax ecx edi
    mov edi, OFFSET secretBuffer
    mov ecx, secretSize
    mov eax, 0
CSP_Loop:
    cmp ecx, 0
    je CSP_Found
    cmp byte ptr [edi + eax], 0Ah
    je CSP_Found
    inc eax
    dec ecx
    jmp CSP_Loop
CSP_Found:
    inc eax
    mov secretRowPitch, eax
    mov edi, OFFSET secretBuffer
    mov ecx, secretSize
    mov dword ptr row, 0
    mov dword ptr col, 0
CSP_FindS:
    cmp ecx, 0
    je CSP_Done
    mov al, [edi]
    cmp al, 0Ah
    je CSP_NewLine
    cmp al, 0Dh
    je CSP_SkipCR
    cmp al, 'S'
    je CSP_FoundS
    inc dword ptr col
    jmp CSP_NextChar
CSP_NewLine:
    inc dword ptr row
    mov dword ptr col, 0
    jmp CSP_NextChar
CSP_SkipCR:
    jmp CSP_NextChar
CSP_FoundS:
    mov eax, col
    mov secretSposX, eax
    mov eax, row
    mov secretSposY, eax
CSP_NextChar:
    inc edi
    dec ecx
    jmp CSP_FindS
CSP_Done:
    ret
CalcSecretPitch ENDP

CheckSpecialTiles PROC USES eax ebx
    movzx eax, marioX
    movzx ebx, marioY
    cmp inSecretRoom, 1
    je CST_CheckSecretExit
call CheckCollision
    cmp al, 'S'
    je CST_EnterSecret
    cmp al, 'D'
    je CST_EnterDeathPart
    cmp al, 'R'
    je CST_Victory
    call CheckLevelTransition
    jmp CST_Done
CST_CheckSecretExit:
    call CheckCollisionSecret
    cmp al, 'S'
    je CST_ExitSecret
    jmp CST_Done
CST_EnterDeathPart:
    ; Check if already IN death room - if so, EXIT back to Level 2 Part 1
    cmp globalPart, 6
    je CST_ExitDeathRoom
    ; Otherwise, enter death room
    mov globalPart, 6
    call LoadCurrentLevel
    call DrawFullMap
    jmp CST_Done

CST_ExitDeathRoom:
    mov globalPart, 4          ; Go back to Level 2 Part 1
    call LoadCurrentLevel
    call DrawFullMap
    jmp CST_Done
CST_EnterSecret:
    cmp secretRoomUsed, 1
    je CST_Done
    mov al, marioX
    mov savedMarioX, al
    mov al, marioY
    mov savedMarioY, al
    mov eax, globalPart
    mov savedGlobalPart, eax
    movzx eax, marioX
    movzx ebx, marioY
    sub ebx, HUD_HEIGHT
    mov ecx, eax
    mov eax, ebx
    imul eax, rowPitch
    add eax, ecx
    mov esi, OFFSET fileBuffer
    mov byte ptr [esi + eax], ' '
    mov inSecretRoom, 1
    mov secretRoomUsed, 1
    mov currentBgColor, SECRET_BG_COLOR
    call FindSecretMarioStart
    call DrawSecretRoom
    jmp CST_Done
CST_ExitSecret:
    mov inSecretRoom, 0
    mov al, savedMarioX
    mov marioX, al
    mov al, savedMarioY
    mov marioY, al
    call SetLevelTheme
    call DrawFullMap
    jmp CST_Done
CST_Victory:
    call ShowVictoryScreen
    jmp CST_Done
CST_Done:
    ret
CheckSpecialTiles ENDP

FindSecretMarioStart PROC USES eax ebx ecx esi
    mov esi, OFFSET secretBuffer
    mov ecx, secretSize
    mov dword ptr row, 0
    mov dword ptr col, 0
FSM_Loop:
    cmp ecx, 0
    je FSM_Done
    mov al, [esi]
    cmp al, 0Ah
    je FSM_NewLine
    cmp al, 0Dh
    je FSM_SkipCR
    cmp al, 'M'
    je FSM_FoundMario
    inc dword ptr col
    jmp FSM_Next
FSM_NewLine:
    inc dword ptr row
    mov dword ptr col, 0
    jmp FSM_Next
FSM_SkipCR:
    jmp FSM_Next
FSM_FoundMario:
    mov eax, col
    mov marioX, al
    mov eax, row
    add eax, HUD_HEIGHT
    mov marioY, al
    mov byte ptr [esi], ' '
    jmp FSM_Done
FSM_Next:
    inc esi
    dec ecx
    jmp FSM_Loop
FSM_Done:
    mov velX, 0
    mov velY, 0
    mov accumX, 0
    mov isGrounded, 0
    ret
FindSecretMarioStart ENDP

CheckCollisionSecret PROC USES esi ecx
    sub ebx, HUD_HEIGHT
    mov ecx, eax
    mov eax, ebx
    imul eax, secretRowPitch
    add eax, ecx
    mov esi, OFFSET secretBuffer
    mov al, [esi + eax]
    ret
CheckCollisionSecret ENDP

DrawSecretRoom PROC USES eax ebx ecx edx esi
    call Clrscr
    call DrawStaticHUD
    mov dword ptr row, HUD_HEIGHT
    mov dword ptr col, 0
    mov esi, OFFSET secretBuffer
    mov ecx, secretSize
DSR_Loop:
    cmp ecx, 0
    je DSR_Done
    mov al, [esi]
    cmp al, 0Dh
    je DSR_SkipCR
    cmp al, 0Ah
    je DSR_NewLine
    cmp al, '#'
    je DSR_Hash
    cmp al, '0'
    je DSR_SecretBlock
    cmp al, 'o'
    je DSR_Coin
    cmp al, 'S'
    je DSR_SecretS
    cmp al, ' '
    je DSR_Space
    mov bl, 15
    mov bh, SECRET_BG_COLOR
    jmp DSR_Print
DSR_Hash:
    mov bl, 6
    mov bh, 6
    mov al, 219
    jmp DSR_PrintAL
DSR_SecretBlock:
    mov bl, 14
    mov bh, 6
    mov al, SECRET_BLOCK_CHAR
    jmp DSR_PrintAL
DSR_Coin:
    mov bl, 14
    mov bh, SECRET_BG_COLOR
    jmp DSR_Print
DSR_SecretS:
    mov bl, yellow               
    mov bh, SECRET_BG_COLOR
    mov al, "o"               
    jmp DSR_PrintAL
DSR_Space:
    mov bl, 0
    mov bh, SECRET_BG_COLOR
    jmp DSR_Print
DSR_Print:
    mov al, [esi]
DSR_PrintAL:
    push eax
    movzx eax, bl
    movzx ebx, bh
    shl ebx, 4
    add eax, ebx
    call SetTextColor
    pop eax
    push eax
    mov dl, byte ptr col
    mov dh, byte ptr row
    call Gotoxy
    pop eax
    call WriteChar
    inc dword ptr col
    jmp DSR_Next
DSR_NewLine:
    inc dword ptr row
    mov dword ptr col, 0
    jmp DSR_Next
DSR_SkipCR:
    inc esi
    dec ecx
    jmp DSR_Loop
DSR_Next:
    inc esi
    dec ecx
    jmp DSR_Loop
DSR_Done:
    mov dh, 2
    mov dl, 35
    call Gotoxy
    mov eax, lightMagenta + (black * 16)
    call SetTextColor
    mov edx, OFFSET strSecretRoom
    call WriteString
    call UpdateMagnetDisplay
    ret
DrawSecretRoom ENDP

CheckLavaCollision PROC USES eax ebx
    movzx eax, marioX
    movzx ebx, marioY
    call CheckCollision
    cmp al, '5'
    je LavaHit
    movzx eax, marioX
    movzx ebx, marioY
    inc ebx
    call CheckCollision
    cmp al, '5'
    je LavaHit
    jmp NoLavaHit
LavaHit:
    dec lives
    cmp lives, 0
    je LavaGameOver
    call ResetLevelPositions
    jmp NoLavaHit
LavaGameOver:
    call ShowGameOverScreen
NoLavaHit:
    ret
CheckLavaCollision ENDP

SetLevelTheme PROC USES eax
    cmp currentLevel, 1
    je SLT_Sky
    cmp currentLevel, 2
    je SLT_Cave
    jmp SLT_Done
SLT_Sky:
    mov levelTheme, THEME_SKY
    mov currentBgColor, SKY_BG_COLOR
    jmp SLT_Done
SLT_Cave:
    mov levelTheme, THEME_CAVE
    mov currentBgColor, CAVE_BG_COLOR
SLT_Done:
    ret
SetLevelTheme ENDP

CheckBossActivation PROC USES eax ebx
    ; 1. GUARD CLAUSE: If already active, stop checking!
    cmp bossActivated, 1
    je CBA_Done

    ; 2. Calculate Distance
    movzx eax, marioX
    mov ebx, bossX
    cmp eax, ebx
    jg CBA_MarioRight
    sub ebx, eax
    mov eax, ebx
    jmp CBA_CheckDist
CBA_MarioRight:
    sub eax, ebx

CBA_CheckDist:
    cmp eax, BOSS_TRIGGER_DIST
    jg CBA_Done
    
    ; 3. ACTIVATE BOSS (Happens only once now)
    mov bossActivated, 1
    
    ; 4. START MUSIC
    mov eax, MUSIC_BOSS
    call SwitchMusic

CBA_Done:
    ret
CheckBossActivation ENDP

UpdateBoss PROC USES eax ebx ecx edx esi edi
    cmp bossActivated, 1
    jne UB_Done
    inc bossTimer
    inc bossFireTimer
    call EraseBoss
    cmp bossTimer, 30
    jl UB_SkipMove
    mov bossTimer, 0
    mov eax, bossX
    add eax, bossDir
    mov ebx, eax
    sub ebx, bossStartX
    cmp ebx, BOSS_MOVE_RANGE
    jg UB_Reverse
    cmp ebx, -BOSS_MOVE_RANGE
    jl UB_Reverse
    mov bossX, eax
    jmp UB_SkipMove
UB_Reverse:
    neg bossDir
UB_SkipMove:
    cmp bossFireTimer, 50
    jl UB_Draw
    mov bossFireTimer, 0
    call BossShootFireball
UB_Draw:
    call DrawBoss
UB_Done:
    ret
UpdateBoss ENDP

EraseBoss PROC USES eax ebx ecx edx
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov ebx, bossX
    mov ecx, bossY
    mov dl, bl
    dec dl
    mov dh, cl
    call Gotoxy
    mov al, ' '
    call WriteChar
    mov dl, bl
    call Gotoxy
    mov al, ' '
    call WriteChar
    inc ecx
    mov dl, bl
    sub dl, 2
    mov dh, cl
    call Gotoxy
    mov al, ' '
    call WriteChar
    mov dl, bl
    dec dl
    call Gotoxy
    mov al, ' '
    call WriteChar
    mov dl, bl
    call Gotoxy
    mov al, ' '
    call WriteChar
    mov dl, bl
    inc dl
    call Gotoxy
    mov al, ' '
    call WriteChar
    inc ecx
    mov dl, bl
    dec dl
    mov dh, cl
    call Gotoxy
    mov al, ' '
    call WriteChar
    mov dl, bl
    inc dl
    call Gotoxy
    mov al, ' '
    call WriteChar
    ret
EraseBoss ENDP

DrawBoss PROC USES eax ebx ecx edx
    mov ebx, bossX
    mov ecx, bossY
    movzx eax, currentBgColor
    shl eax, 4
    add eax, 12
    call SetTextColor
    mov dl, bl
    dec dl
    mov dh, cl
    call Gotoxy
    mov al, FIRE_CHAR
    call WriteChar
    movzx eax, currentBgColor
    shl eax, 4
    add eax, 14
    call SetTextColor
    mov dl, bl
    call Gotoxy
    mov al, BOSS_FACE_CHAR
    call WriteChar
    inc ecx
    movzx eax, currentBgColor
    shl eax, 4
    add eax, 14
    call SetTextColor
    mov dl, bl
    sub dl, 2
    mov dh, cl
    call Gotoxy
    mov al, BOSS_HAND_CHAR
    call WriteChar
    movzx eax, currentBgColor
    shl eax, 4
    add eax, red
    call SetTextColor
    mov dl, bl
    dec dl
    call Gotoxy
    mov al, BOSS_BODY_CHAR
    call WriteChar
    mov dl, bl
    call Gotoxy
    mov al, BOSS_BODY_CHAR
    call WriteChar
    mov dl, bl
    inc dl
    call Gotoxy
    mov al, BOSS_BODY_CHAR
    call WriteChar
    inc ecx
    mov dl, bl
    dec dl
    mov dh, cl
    call Gotoxy
    mov al, BOSS_BODY_CHAR
    call WriteChar
    mov dl, bl
    inc dl
    call Gotoxy
    mov al, BOSS_BODY_CHAR
    call WriteChar
    ret
DrawBoss ENDP

BossShootFireball PROC USES eax ebx ecx esi
    xor esi, esi
    mov ecx, MAX_FIREBALLS
BSF_FindSlot:
    cmp esi, ecx
    jae BSF_NoSlot
    cmp byte ptr fireballActive[esi], 0
    je BSF_FoundSlot
    inc esi
    jmp BSF_FindSlot
BSF_FoundSlot:
    mov eax, bossX
    dec eax
    mov DWORD PTR fireballX[esi*4], eax
    mov eax, bossY
    mov DWORD PTR fireballY[esi*4], eax
    mov byte ptr fireballActive[esi], 1
    mov byte ptr fireballState[esi], 1
BSF_NoSlot:
    ret
BossShootFireball ENDP

UpdateFireballs PROC USES eax ebx ecx edx esi edi
    inc fireballTimer
    cmp fireballTimer, 3
    jl UF_Done
    mov fireballTimer, 0
    xor esi, esi
    mov ecx, MAX_FIREBALLS
UF_Loop:
    cmp esi, ecx
    jae UF_Done
    cmp byte ptr fireballActive[esi], 0
    je UF_Next
    mov dl, byte ptr DWORD PTR fireballX[esi*4]
    mov dh, byte ptr DWORD PTR fireballY[esi*4]
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar
    cmp byte ptr fireballState[esi], 1
    je UF_Falling
    cmp byte ptr fireballState[esi], 2
    je UF_Sliding
    jmp UF_Next
UF_Falling:
    mov eax, DWORD PTR fireballY[esi*4]
    inc eax
    push ecx
    push esi
    mov ebx, eax
    mov eax, DWORD PTR fireballX[esi*4]
    call CheckCollision
    pop esi
    pop ecx
    cmp al, ' '
    je UF_ContinueFall
    cmp al, 'o'
    je UF_ContinueFall
    mov byte ptr fireballState[esi], 2
    jmp UF_DrawFireball
UF_ContinueFall:
    mov eax, DWORD PTR fireballY[esi*4]
    inc eax
    mov DWORD PTR fireballY[esi*4], eax
    jmp UF_DrawFireball
UF_Sliding:
    mov eax, DWORD PTR fireballX[esi*4]
    dec eax
    cmp eax, 1
    jl UF_Deactivate
    push ecx
    push esi
    mov ebx, DWORD PTR fireballY[esi*4]
    call CheckCollision
    pop esi
    pop ecx
    cmp al, ' '
    jne UF_Deactivate
    mov eax, DWORD PTR fireballX[esi*4]
    dec eax
    mov DWORD PTR fireballX[esi*4], eax
    jmp UF_DrawFireball
UF_Deactivate:
    mov byte ptr fireballActive[esi], 0
    mov byte ptr fireballState[esi], 0
    jmp UF_Next
UF_DrawFireball:
    mov dl, byte ptr DWORD PTR fireballX[esi*4]
    mov dh, byte ptr DWORD PTR fireballY[esi*4]
    call Gotoxy
    mov eax, 12 + (0 * 16)
    call SetTextColor
    mov al, FIRE_CHAR
    call WriteChar
UF_Next:
    inc esi
    jmp UF_Loop
UF_Done:
    ret
UpdateFireballs ENDP

CheckFireballCollision PROC USES eax ebx ecx esi
    xor esi, esi
    mov ecx, MAX_FIREBALLS
CFC_Loop:
    cmp esi, ecx
    jae CFC_Done
    cmp byte ptr fireballActive[esi], 0
    je CFC_Next
    movzx eax, marioX
    cmp eax, DWORD PTR fireballX[esi*4]
    jne CFC_Next
    movzx eax, marioY
    cmp eax, DWORD PTR fireballY[esi*4]
    jne CFC_Next
    mov byte ptr fireballActive[esi], 0
    mov byte ptr fireballState[esi], 0
    dec lives
    cmp lives, 0
    je CFC_GameOver
    call ResetLevelPositions
    jmp CFC_Done
CFC_Next:
    inc esi
    jmp CFC_Loop
CFC_GameOver:
    call ShowGameOverScreen
CFC_Done:
    ret
CheckFireballCollision ENDP

CheckBossCollision PROC USES eax ebx ecx edx
    movzx eax, marioX
    movzx ebx, marioY
    mov ecx, bossX
    mov edx, bossY
    mov edi, ecx
    sub edi, 2
    cmp eax, edi
    jl CBC_CheckStomp
    mov edi, ecx
    inc edi
    cmp eax, edi
    jg CBC_CheckStomp
    cmp ebx, edx
    jl CBC_CheckStomp
    mov edi, edx
    add edi, 2
    cmp ebx, edi
    jg CBC_CheckStomp
    dec lives
    cmp lives, 0
    je CBC_GameOver
    call ResetLevelPositions
    jmp CBC_Done
CBC_CheckStomp:
    cmp velY, 0
    jle CBC_Done
    movzx ebx, marioY
    mov edx, bossY
    dec edx
    cmp ebx, edx
    jne CBC_Done
    movzx eax, marioX
    mov ecx, bossX
    mov edi, ecx
    sub edi, 2
    cmp eax, edi
    jl CBC_Done
    mov edi, ecx
    inc edi
    cmp eax, edi
    jg CBC_Done
    dec bossHealth
    add score, 200
    mov velY, -1
    mov gravityTimer, -2
    mov isGrounded, 0
    cmp bossHealth, 0
    jg CBC_Done
    mov bossAlive, 0
    call EraseBoss
    add score, 1000
CBC_Done:
    ret
CBC_GameOver:
    call ShowGameOverScreen
CheckBossCollision ENDP

ClearBoss PROC USES eax ecx esi
    mov bossExists, 0
    mov bossAlive, 0
    mov bossActivated, 0
    mov bossX, 0
    mov bossY, 0
    mov bossStartX, 0
    mov bossDir, -1
    ; Ye bhi boss ki health hai
    mov bossHealth, 5
    mov bossTimer, 0
    mov bossFireTimer, 0
    xor esi, esi
    mov ecx, MAX_FIREBALLS
CB_Loop:
    cmp esi, ecx
    jae CB_Done
    mov DWORD PTR fireballX[esi*4], 0
    mov DWORD PTR fireballY[esi*4], 0
    mov byte ptr fireballActive[esi], 0
    mov byte ptr fireballState[esi], 0
    inc esi
    jmp CB_Loop
CB_Done:
    mov fireballTimer, 0
    ret
ClearBoss ENDP

ApplyMagnetEffect PROC USES eax ebx ecx edx esi edi
    movzx esi, marioX
    movzx edi, marioY
    mov eax, esi
    sub eax, MAGNET_RANGE
    cmp eax, 1
    jge AME_ColStartOK
    mov eax, 1
AME_ColStartOK:
    mov ecx, eax
    mov eax, esi
    add eax, MAGNET_RANGE
    cmp eax, 77
    jle AME_ColEndOK
    mov eax, 77
AME_ColEndOK:
    push eax
    mov eax, edi
    sub eax, MAGNET_RANGE
    cmp eax, HUD_HEIGHT
    jge AME_RowStartOK
    mov eax, HUD_HEIGHT
AME_RowStartOK:
    mov edx, eax
    mov eax, edi
    add eax, MAGNET_RANGE
    cmp eax, 24
    jle AME_RowEndOK
    mov eax, 24
AME_RowEndOK:
    mov ebx, eax
AME_RowLoop:
    cmp edx, ebx
    jg AME_Done
    push ecx
    pop ecx
    mov eax, [esp]
AME_ColLoop:
    cmp ecx, eax
    jg AME_NextRow
    cmp ecx, esi
    jne AME_CheckTile
    cmp edx, edi
    je AME_NextCol
AME_CheckTile:
    push eax
    push ebx
    push ecx
    push edx
    mov eax, ecx
    mov ebx, edx
    cmp inSecretRoom, 1
    je AME_CheckSecret
    call CheckCollision
    jmp AME_CheckCoin
AME_CheckSecret:
    call CheckCollisionSecret
AME_CheckCoin:
    cmp al, 'o'
    jne AME_NotCoin
    pop edx
    pop ecx
    push ecx
    push edx
    mov eax, ecx
    mov ebx, edx
    call CollectCoinAt
AME_NotCoin:
    pop edx
    pop ecx
    pop ebx
    pop eax
AME_NextCol:
    inc ecx
    jmp AME_ColLoop
AME_NextRow:
    mov ecx, esi
    sub ecx, MAGNET_RANGE
    cmp ecx, 1
    jge AME_ColResetOK
    mov ecx, 1
AME_ColResetOK:
    inc edx
    jmp AME_RowLoop
AME_Done:
    pop eax
    ret
ApplyMagnetEffect ENDP

CollectCoinAt PROC USES esi ecx edx
    push eax
    push ebx
    sub ebx, HUD_HEIGHT
    mov ecx, eax
    mov eax, ebx
    cmp inSecretRoom, 1
    je CCA_Secret
    imul eax, rowPitch
    add eax, ecx
    mov esi, OFFSET fileBuffer
    jmp CCA_Remove
CCA_Secret:
    imul eax, secretRowPitch
    add eax, ecx
    mov esi, OFFSET secretBuffer
CCA_Remove:
    mov byte ptr [esi + eax], ' '
    inc coins
    add score, 100
    pop ebx
    pop eax
    push eax
    mov dl, al
    mov dh, bl
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar
    pop eax
    ; --- PLAY COIN SOUND ---
    INVOKE MakeSound, OFFSET coinSoundFile, SND_ASYNC
    ret
CollectCoinAt ENDP

UpdateMagnetDisplay PROC USES eax edx
    mov dh, 27
    mov dl, 35
    call Gotoxy
    cmp magnetEnabled, 1
    je MagnetIsOn
    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov edx, OFFSET strMagnet
    call WriteString
    mov al, ' '
    call WriteChar
    mov edx, OFFSET strOff
    call WriteString
    jmp MagnetDisplayDone
MagnetIsOn:
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov edx, OFFSET strMagnet
    call WriteString
    mov al, ' '
    call WriteChar
    mov edx, OFFSET strOn
    call WriteString
MagnetDisplayDone:
    ret
UpdateMagnetDisplay ENDP

LoadCurrentLevel PROC USES ebx ecx edx esi edi
    call ClearGoombas
    call ClearBoss

    ;YE pura kaam hamne Music add krne ke leye kia level ke
    cmp currentLevel, 2
    jne CheckMusicDone
    cmp currentPart, 1
    jne CheckMusicDone
    
    mov eax, MUSIC_LEVEL2
    call SwitchMusic

CheckMusicDone:
    ;Music wala kaam khatam hoa
    call SetLevelTheme
    mov eax, globalPart
    cmp eax, 1
    je LoadL1P1
    cmp eax, 2
    je LoadL1P2
    cmp eax, 3
    je LoadL1P3
    cmp eax, 4
    je LoadL2P1
    cmp eax, 5
    je LoadL2P2
    cmp eax, 6
    je LoadL2P3
    jmp LoadFailed
    jmp LoadFailed
LoadL1P1:
    mov edx, OFFSET levelFile1_1
    mov currentLevel, 1
    mov currentPart, 1
    jmp DoLoadFile
LoadL1P2:
    mov edx, OFFSET levelFile1_2
    mov currentLevel, 1
    mov currentPart, 2
    jmp DoLoadFile
LoadL1P3:
    mov edx, OFFSET levelFile1_3
    mov currentLevel, 1
    mov currentPart, 3
    jmp DoLoadFile
LoadL2P1:
    mov eax, MUSIC_LEVEL2
    call SwitchMusic
    mov edx, OFFSET levelFile2_1
    mov currentLevel, 2
    mov currentPart, 1
    jmp DoLoadFile
LoadL2P2:
    mov edx, OFFSET levelFile2_2
    mov currentLevel, 2
    mov currentPart, 2
    jmp DoLoadFile
LoadL2P3:
    mov edx, OFFSET levelFile2_3
    mov currentLevel, 2
    mov currentPart, 3
    jmp DoLoadFile
DoLoadFile:
    call SetLevelTheme
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je LoadFailed
    mov ebx, eax
    mov edx, OFFSET fileBuffer
    mov ecx, SIZEOF fileBuffer
    call ReadFromFile
    mov fileSize, eax
    mov eax, ebx
    call CloseFile
    mov edi, OFFSET fileBuffer
    mov ecx, fileSize
    mov eax, 0
CalcPitchLoop:
    cmp ecx, 0
    je FoundPitch
    cmp byte ptr [edi + eax], 0Ah
    je FoundPitch
    inc eax
    dec ecx
    jmp CalcPitchLoop
FoundPitch:
    inc eax
    mov rowPitch, eax
    call FindEntities
    call UpdateWorldString
    mov eax, 1
    ret
LoadFailed:
    mov eax, 0
    ret
LoadCurrentLevel ENDP

ClearGoombas PROC USES eax ecx edi
    mov goombaCount, 0
    mov goombaTimer, 0
    mov ecx, MAX_GOOMBAS
    xor eax, eax
ClearLoop:
    cmp ecx, 0
    je ClearDone
    dec ecx
    mov DWORD PTR goombaX[ecx*4], 0
    mov DWORD PTR goombaY[ecx*4], 0
    mov DWORD PTR goombaPrevX[ecx*4], 0
    mov DWORD PTR goombaPrevY[ecx*4], 0
    mov DWORD PTR goombaDir[ecx*4], 0
    mov byte ptr goombaAlive[ecx], 0
    jmp ClearLoop
ClearDone:
    ret
ClearGoombas ENDP

FindEntities PROC USES eax ebx ecx edx esi
    mov esi, OFFSET fileBuffer
    mov ecx, fileSize
    mov dword ptr row, 0
    mov dword ptr col, 0
FE_Loop:
    cmp ecx, 0
    je FE_Done
    mov al, [esi]
    cmp al, 0Dh
    je FE_Skip
    cmp al, 0Ah
    je FE_Newline
    cmp al, 'M'
    je FE_FoundMario
    cmp al, '3'
    je FE_FoundGoomba
    cmp al, 'F'
    je FE_FoundFlag
    cmp al, 'A'
    je FE_FoundBoss
    jmp FE_Next
FE_FoundGoomba:
    mov eax, goombaCount
    cmp eax, MAX_GOOMBAS
    jae FE_SkipGoomba
    mov edx, col
    mov DWORD PTR goombaX[eax*4], edx
    mov DWORD PTR goombaPrevX[eax*4], edx
    mov edx, row
    add edx, HUD_HEIGHT
    mov DWORD PTR goombaY[eax*4], edx
    mov DWORD PTR goombaPrevY[eax*4], edx
    mov DWORD PTR goombaDir[eax*4], -1
    mov byte ptr goombaAlive[eax], 1
    inc dword ptr goombaCount
    mov byte ptr [esi], ' '
FE_SkipGoomba:
    jmp FE_Next
FE_Newline:
    inc dword ptr row
    mov dword ptr col, 0
    jmp FE_Skip
FE_FoundMario:
    mov eax, col
    mov byte ptr marioX, al
    mov byte ptr startX, al
    mov eax, row
    add eax, HUD_HEIGHT
    mov byte ptr marioY, al
    mov byte ptr startY, al
    mov byte ptr [esi], ' '
    jmp FE_Next
FE_FoundFlag:
    jmp FE_Next
FE_FoundBoss:
    mov bossExists, 1
    mov bossAlive, 1
    mov bossActivated, 0
    mov eax, col
    mov bossX, eax
    mov bossStartX, eax
    mov eax, row
    add eax, HUD_HEIGHT
    mov bossY, eax
    ; Ye Boss ki health hai
    mov bossHealth, 5
    mov bossDir, -1
    mov byte ptr [esi - 1], ' '
    mov byte ptr [esi], ' '
    mov eax, rowPitch
    push esi
    add esi, eax
    mov byte ptr [esi - 2], ' '
    mov byte ptr [esi - 1], ' '
    mov byte ptr [esi], ' '
    mov byte ptr [esi + 1], ' '
    add esi, eax
    mov byte ptr [esi - 1], ' '
    mov byte ptr [esi + 1], ' '
    pop esi
    jmp FE_Next
FE_Skip:
    inc esi
    dec ecx
    jmp FE_Loop
FE_Next:
    inc dword ptr col
    inc esi
    dec ecx
    jmp FE_Loop
FE_Done:
    mov velX, 0
    mov velY, 0
    mov accumX, 0
    mov gravityTimer, 0
    mov isGrounded, 0
    mov isJumping, 0
    mov jumpHoldTime, 0
    mov canExtendJump, 0
    ret
FindEntities ENDP

CheckLevelTransition PROC USES eax ebx
    cmp inSecretRoom, 1
    je CLT_NoTransition
    movzx eax, marioX
    cmp eax, 77
    jl CLT_NoTransition
    movzx eax, marioX
    movzx ebx, marioY
    call CheckCollision
    cmp al, 'F'
    je CLT_DoTransition
    cmp al, 'R'
    je CLT_Victory
    movzx eax, marioX
    inc eax
    cmp eax, 79
    jge CLT_CheckEdge
    movzx ebx, marioY
    call CheckCollision
    cmp al, 'F'
    je CLT_DoTransition
    cmp al, 'R'
    je CLT_Victory
    jmp CLT_NoTransition
CLT_CheckEdge:
    movzx eax, marioX
    cmp eax, 78
    jge CLT_DoTransition
    jmp CLT_NoTransition
CLT_DoTransition:
    ; If in death part (6), go back to Level2Part1 (part 4)
    cmp globalPart, 6
    je CLT_BackToL2P1
    mov eax, globalPart
    inc eax
    cmp eax, TOTAL_PARTS
    jg CLT_WinGame
    mov globalPart, eax
    jmp CLT_LoadNext
CLT_BackToL2P1:
    mov globalPart, 4
CLT_LoadNext:
    call LoadCurrentLevel
    cmp eax, 0
    je CLT_LoadError
    call DrawFullMap
    jmp CLT_NoTransition
CLT_Victory:
    call ShowVictoryScreen
CLT_WinGame:
    call ShowVictoryScreen
CLT_LoadError:
    mov edx, OFFSET errFileNotFound
    call WriteString
    call ReadChar
    exit
CLT_NoTransition:
    ret
CheckLevelTransition ENDP

UpdateWorldString PROC USES eax
    mov eax, currentLevel
    add al, '0'
    mov strWorldVal[0], al
    mov eax, currentPart
    add al, '0'
    mov strWorldVal[2], al
    ret
UpdateWorldString ENDP

DrawFullMap PROC
    call Clrscr
    call DrawStaticHUD
    mov dword ptr row, HUD_HEIGHT
    mov dword ptr col, 0
    mov esi, OFFSET fileBuffer
    mov ecx, fileSize
RenderLoop:
    cmp ecx, 0
    je RenderDone
    mov al, [esi]
    cmp al, 0Dh
    je SkipChar
    cmp al, 0Ah
    je NewLine
    cmp al, '#'
    je HandleHash
    cmp al, '1'
    je HandleOne
    cmp al, '4'
    je HandleFour
    cmp al, '?'
    je HandleQuestion
    cmp al, '='
    je HandleEqual
    cmp al, 'o'
    je HandleCoin
    cmp al, 'F'
    je HandleFlag
    cmp al, 'R'
    je HandleVictoryFlag
    cmp al, 'S'
    je HandleSecretS
    cmp al, 'D'
    je HandleDeathD
    cmp al, '7'
    je HandleSeven
    cmp al, '5'
    je HandleFive
    cmp al, '/'
    je HandleForwardSlash
    cmp al, '6'
    je HandleSix
    cmp al, ' '
    je HandleSpace
    mov bl, 15
    mov bh, currentBgColor
    jmp PrintChar
HandleForwardSlash:
    mov bl, currentBgColor
    mov bh, 6
    mov al, 220
    jmp PrintCharAL
HandleSeven:
    mov bl, 7
    mov bh, 8
    mov al, 178
    jmp PrintCharAL
HandleFive:
    mov bl, 12
    mov bh, 4
    mov al, 176
    jmp PrintCharAL
HandleSix:
    mov bl, 13
    mov bh, currentBgColor
    mov al, 219
    jmp PrintCharAL
HandleHash:
    mov bl, 6
    mov bh, 6
    mov al, 219
    jmp PrintCharAL
HandleOne:
    mov bl, 2
    mov bh, 2
    mov al, 219
    jmp PrintCharAL
HandleFour:
    mov bl, 14
    mov bh, 14
    mov al, 219
    jmp PrintCharAL
HandleQuestion:
    mov bl, 0
    mov bh, 6
    jmp PrintChar
HandleEqual:
    mov bl, 12
    mov bh, currentBgColor
    jmp PrintChar
HandleCoin:
    mov bl, 14
    mov bh, currentBgColor
    jmp PrintChar
HandleFlag:
    mov bl, 10
    mov bh, currentBgColor
    jmp PrintChar
HandleVictoryFlag:
    mov bl, 14
    mov bh, currentBgColor
    jmp PrintChar
HandleDeathD:
    mov bl, yellow
    mov bh, currentBgColor
    mov al, "O"
    jmp PrintCharAL
HandleSecretS:
    cmp secretRoomUsed, 1
    je HandleSpace             
    mov bl, yellow           
    mov bh, currentBgColor
    mov al, "o"               
    jmp PrintCharAL
HandleSpace:
    mov bl, 0
    mov bh, currentBgColor
    jmp PrintChar
PrintChar:
    mov al, [esi]
PrintCharAL:
    push eax
    movzx eax, bl
    movzx ebx, bh
    shl ebx, 4
    add eax, ebx
    call SetTextColor
    pop eax
    push eax
    mov dl, byte ptr col
    mov dh, byte ptr row
    call Gotoxy
    pop eax
    call WriteChar
    inc dword ptr col
    jmp NextChar
NewLine:
    inc dword ptr row
    mov dword ptr col, 0
    jmp NextChar
SkipChar:
    inc esi
    dec ecx
    jmp RenderLoop
NextChar:
    inc esi
    dec ecx
    jmp RenderLoop
RenderDone:
    call DrawGoombas
    cmp bossAlive, 1
    jne SkipBossDraw
    call DrawBoss
SkipBossDraw:
    call UpdateMagnetDisplay
    ret
DrawFullMap ENDP

UpdateGoombas PROC USES eax ebx ecx edx esi edi
    inc goombaTimer
    cmp goombaTimer, 4
    jl UG_JustDraw
    mov goombaTimer, 0
    jmp UG_DoUpdate
UG_JustDraw:
    call DrawGoombas
    ret
UG_DoUpdate:
    mov ecx, goombaCount
    cmp ecx, 0
    je UG_End
    xor esi, esi
UG_Loop:
    cmp esi, ecx
    jae UG_DrawAll
    mov al, goombaAlive[esi]
    cmp al, 1
    jne UG_Next
    mov eax, DWORD PTR goombaX[esi*4]
    mov DWORD PTR goombaPrevX[esi*4], eax
    mov eax, DWORD PTR goombaY[esi*4]
    mov DWORD PTR goombaPrevY[esi*4], eax
    mov dl, byte ptr DWORD PTR goombaPrevX[esi*4]
    mov dh, byte ptr DWORD PTR goombaPrevY[esi*4]
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar
    mov eax, DWORD PTR goombaX[esi*4]
    mov ebx, DWORD PTR goombaY[esi*4]
    mov edx, DWORD PTR goombaDir[esi*4]
    mov edi, eax
    add edi, edx
    cmp edi, 1
    jl UG_TurnAround
    cmp edi, 77
    jg UG_TurnAround
    push esi
    push ecx
    mov eax, edi
    call CheckCollisionGoomba
    pop ecx
    pop esi
    cmp al, ' '
    jne UG_TurnAround
    cmp al, 'o'
    je UG_CanMove
UG_CanMove:
    push esi
    push ecx
    mov eax, edi
    mov ebx, DWORD PTR goombaY[esi*4]
    inc ebx
    call CheckCollisionGoomba
    pop ecx
    pop esi
    cmp al, ' '
    je UG_TurnAround
    cmp al, 'o'
    je UG_TurnAround
    mov DWORD PTR goombaX[esi*4], edi
    jmp UG_Next
UG_TurnAround:
    mov eax, DWORD PTR goombaDir[esi*4]
    neg eax
    mov DWORD PTR goombaDir[esi*4], eax
UG_Next:
    inc esi
    jmp UG_Loop
UG_DrawAll:
    call DrawGoombas
UG_End:
    ret
UpdateGoombas ENDP

DrawGoombas PROC USES eax ebx ecx edx esi
    mov ecx, goombaCount
    cmp ecx, 0
    je DG_End
    xor esi, esi
DG_Loop:
    cmp esi, ecx
    jae DG_End
    mov al, goombaAlive[esi]
    cmp al, 1
    jne DG_SkipDraw
    mov dl, byte ptr DWORD PTR goombaX[esi*4]
    mov dh, byte ptr DWORD PTR goombaY[esi*4]
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    add eax, 6
    call SetTextColor
    mov al, GOOMBA_CHAR
    call WriteChar
DG_SkipDraw:
    inc esi
    jmp DG_Loop
DG_End:
    ret
DrawGoombas ENDP

CheckCollisionGoomba PROC USES esi ecx edx
    push ebx
    push eax
    sub ebx, HUD_HEIGHT
    cmp ebx, 0
    jl CCG_ReturnWall
    mov ecx, eax
    mov eax, ebx
    imul eax, rowPitch
    add eax, ecx
    cmp eax, fileSize
    jae CCG_ReturnWall
    mov esi, OFFSET fileBuffer
    mov al, [esi + eax]
    jmp CCG_Done
CCG_ReturnWall:
    mov al, '#'
CCG_Done:
    pop edx
    pop ebx
    ret
CheckCollisionGoomba ENDP

CheckGoombaCollision PROC USES eax ebx ecx esi
    mov ecx, goombaCount
    cmp ecx, 0
    je CGC_End
    xor esi, esi
CGC_Loop:
    cmp esi, ecx
    jae CGC_End
    cmp byte ptr goombaAlive[esi], 1
    jne CGC_Next
    movzx eax, marioX
    mov ebx, DWORD PTR goombaX[esi*4]
    cmp eax, ebx
    jne CGC_Next
    movzx eax, marioY
    mov ebx, DWORD PTR goombaY[esi*4]
    cmp velY, 0
    jle CGC_CheckDeath
    mov edx, ebx
    sub edx, 2
    cmp eax, edx
    jl CGC_Next
    cmp eax, ebx
    jg CGC_Next
    mov byte ptr goombaAlive[esi], 0
    add score, 100
    mov velY, -1
    mov gravityTimer, -2
    mov isGrounded, 0
    mov dl, byte ptr DWORD PTR goombaX[esi*4]
    mov dh, byte ptr DWORD PTR goombaY[esi*4]
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar
    jmp CGC_Next
CGC_CheckDeath:
    cmp eax, ebx
    jne CGC_Next
    dec lives
    cmp lives, 0
    je GameOver
    call ResetLevelPositions
    jmp CGC_End
CGC_Next:
    inc esi
    jmp CGC_Loop
CGC_End:
    ret
GameOver:
    call ShowGameOverScreen
    ret
CheckGoombaCollision ENDP

ResetLevelPositions PROC
    mov al, startX
    mov marioX, al
    mov al, startY
    mov marioY, al
    mov velX, 0
    mov velY, 0
    mov accumX, 0
    mov gravityTimer, 0
    mov isGrounded, 0
    mov isJumping, 0
    mov jumpHoldTime, 0
    mov canExtendJump, 0
    cmp inSecretRoom, 1
    je RLP_Secret
    call DrawFullMap
    jmp RLP_Done
RLP_Secret:
    call DrawSecretRoom
RLP_Done:
    ret
ResetLevelPositions ENDP

ShowPauseMenu PROC
    call Clrscr
    mov esi, OFFSET pauseBuffer
    mov ecx, pauseSize
RenderPauseLoop:
    cmp ecx, 0
    je PauseInputLoop
    mov al, [esi]
    cmp al, 0Dh
    je RPL_SkipCR
    cmp al, '='
    je ColorRed
    cmp al, '-'
    je ColorGray
    cmp al, '['
    je ColorCyan
    cmp al, ']'
    je ColorCyan
    cmp al, '*'
    je ColorYellow
    mov eax, white + (black * 16)
    call SetTextColor
    jmp RPL_Print
ColorRed:
    mov eax, lightRed + (black * 16)
    call SetTextColor
    jmp RPL_Print
ColorGray:
    mov eax, gray + (black * 16)
    call SetTextColor
    jmp RPL_Print
ColorCyan:
    mov eax, cyan + (black * 16)
    call SetTextColor
    jmp RPL_Print
ColorYellow:
    mov eax, yellow + (black * 16)
    call SetTextColor
    jmp RPL_Print
RPL_Print:
    mov al, [esi]
    call WriteChar
    inc esi
    dec ecx
    jmp RenderPauseLoop
RPL_SkipCR:
    inc esi
    dec ecx
    jmp RenderPauseLoop
    ; Draw Save Game option
    mov dh, 14
    mov dl, 30
    call Gotoxy
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov edx, OFFSET strSaveGame
    call WriteString

PauseInputLoop:
    call ReadChar
    cmp al, '1'
    je ResumeGame
    cmp al, '2'
    je ExitFromPause
    cmp al, 's'
    je SaveGameOption
    cmp al, 'p'
    je ResumeGame
    cmp al, 'P'
    je ResumeGame
    cmp al, 27
    je ExitFromPause
    jmp PauseInputLoop
    SaveGameOption:
    call SaveProgress
    ; Show confirmation
    mov dh, 16
    mov dl, 30
    call Gotoxy
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov edx, OFFSET strGameSaved
    call WriteString
    call ReadChar
    jmp ResumeGame
ResumeGame:
    cmp inSecretRoom, 1
    je ResumeSecret
    call DrawFullMap
    ret
ResumeSecret:
    call DrawSecretRoom
    ret
ExitFromPause:
    exit
ShowPauseMenu ENDP

DrawStaticHUD PROC
    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov dh, 0
    mov dl, 3
    call Gotoxy
    mov edx, OFFSET strMario
    call WriteString
    mov eax, yellow + (black * 16)
    call SetTextColor
    mov dh, 0
    mov dl, 22
    call Gotoxy
    mov edx, OFFSET strCoinsLabel
    call WriteString
    mov eax, cyan + (black * 16)
    call SetTextColor
    mov dh, 0
    mov dl, 40
    call Gotoxy
    mov edx, OFFSET strWorld
    call WriteString
    mov eax, lightRed + (black * 16)
    call SetTextColor
    mov dh, 0
    mov dl, 58
    call Gotoxy
    mov edx, OFFSET strTime
    call WriteString
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov dh, 0
    mov dl, 71
    call Gotoxy
    mov edx, OFFSET strLives
    call WriteString
    ret
DrawStaticHUD ENDP

UpdateHUD PROC
    mov eax, white + (black * 16)
    call SetTextColor
    mov dh, 1
    mov dl, 3
    call Gotoxy
    mov eax, score
    call WriteDec
    mov dh, 1
    mov dl, 22
    call Gotoxy
    mov edx, OFFSET strX
    call WriteString
    mov eax, coins
    call WriteDec
    mov dh, 1
    mov dl, 40
    call Gotoxy
    mov edx, OFFSET strWorldVal
    call WriteString
    mov dh, 1
    mov dl, 58
    call Gotoxy
    mov eax, gameTime
    call WriteDec
    mov al, ' '
    call WriteChar
    mov dh, 1
    mov dl, 71
    call Gotoxy
    mov edx, OFFSET strX
    call WriteString
    mov eax, lives
    call WriteDec
    ret
UpdateHUD ENDP

UpdateGameTimer PROC
    inc frameCounter
    cmp frameCounter, 30
    jl EndTimerUpdate
    mov frameCounter, 0
    cmp gameTime, 0
    je TimeUp
    dec gameTime
TimeUp:
EndTimerUpdate:
    ret
UpdateGameTimer ENDP

RemoveCoin PROC USES esi ecx
    sub ebx, HUD_HEIGHT
    mov ecx, eax
    mov eax, ebx
    imul eax, rowPitch
    add eax, ecx
    mov esi, OFFSET fileBuffer
    mov byte ptr [esi + eax], ' '
    ret
RemoveCoin ENDP

CheckCollision PROC USES esi ecx
    sub ebx, HUD_HEIGHT
    mov ecx, eax
    mov eax, ebx
    imul eax, rowPitch
    add eax, ecx
    mov esi, OFFSET fileBuffer
    mov al, [esi + eax]
    ret
CheckCollision ENDP

; =================================================
; SAVE PROGRESS TO FILE
; =================================================
SaveProgress PROC USES eax ebx ecx edx esi edi
    ; Clear buffer
    mov edi, OFFSET progressBuffer
    mov ecx, SIZEOF progressBuffer
    mov al, 0
    rep stosb

    mov edi, OFFSET progressBuffer

    ; 1. Copy player name
    mov esi, OFFSET playerName
SP_CopyName:
    mov al, [esi]
    cmp al, 0
    je SP_AddSep1
    mov [edi], al
    inc esi
    inc edi
    jmp SP_CopyName

SP_AddSep1:
    mov byte ptr [edi], '-'
    inc edi

    ; 2. Add globalPart (numeric)
    mov eax, globalPart
    call WriteNumToBuffer

    mov byte ptr [edi], '-'
    inc edi

    ; 3. Add coins
    mov eax, coins
    call WriteNumToBuffer

    mov byte ptr [edi], '-'
    inc edi

    ; 4. Add score
    mov eax, score
    call WriteNumToBuffer

    mov byte ptr [edi], '-'
    inc edi

    ; 5. Add time
    mov eax, gameTime
    call WriteNumToBuffer

    mov byte ptr [edi], '-'
    inc edi

    ; 6. Add lives
    mov eax, lives
    call WriteNumToBuffer

    ; Add CRLF so file is a proper line
    mov byte ptr [edi], 0Dh
    inc edi
    mov byte ptr [edi], 0Ah
    inc edi

    ; Calculate bytes to write
    mov eax, edi
    sub eax, OFFSET progressBuffer
    mov progressBytes, eax

    ; Write to file
    mov edx, OFFSET progressFile
    call CreateOutputFile
    cmp eax, INVALID_HANDLE_VALUE
    je SP_Error

    mov progressHandle, eax
    mov edx, OFFSET progressBuffer
    mov ecx, progressBytes
    call WriteToFile
    mov eax, progressHandle
    call CloseFile

SP_Error:
    ret
SaveProgress ENDP


; Helper: Write number to buffer (EDI points to buffer)
WriteNumToBuffer PROC USES ebx ecx edx
    mov ecx, 0
    mov ebx, 10
    
    cmp eax, 0
    jne WNB_DivLoop
    mov byte ptr [edi], '0'
    inc edi
    ret
    
WNB_DivLoop:
    xor edx, edx
    div ebx
    push edx
    inc ecx
    cmp eax, 0
    jne WNB_DivLoop
    
WNB_PopLoop:
    pop eax
    add al, '0'
    mov [edi], al
    inc edi
    loop WNB_PopLoop
    
    ret
WriteNumToBuffer ENDP

; =================================================
; LOAD PROGRESS FROM FILE
; =================================================
LoadProgress PROC USES eax ebx ecx edx esi edi
    mov hasSavedGame, 0

    ; Clear buffer
    mov edi, OFFSET progressBuffer
    mov ecx, SIZEOF progressBuffer
    mov al, 0
    rep stosb

    ; Try to open file
    mov edx, OFFSET progressFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je LP_NoFile

    mov progressHandle, eax
    mov edx, OFFSET progressBuffer
    mov ecx, SIZEOF progressBuffer
    call ReadFromFile
    mov progressBytes, eax
    mov eax, progressHandle
    call CloseFile

    ; Check if file was empty
    cmp progressBytes, 0
    je LP_NoFile

    ; Null-terminate (safe)
    mov edi, OFFSET progressBuffer
    add edi, progressBytes
    mov byte ptr [edi], 0

    ; Parse the buffer: Name-Level-Coins-Score-Time-Lives
    mov esi, OFFSET progressBuffer

    ; 1. Skip name (find first '-')
LP_SkipName:
    mov al, [esi]
    cmp al, 0
    je LP_NoFile
    cmp al, '-'
    je LP_GotName
    inc esi
    jmp LP_SkipName

LP_GotName:
    inc esi  ; Skip '-' - now ESI at start of level token

    ; 2. Parse globalPart (support LevelXPartY or numeric)
    call ParseLevelOrNumber
    mov savedLevel, eax

    ; current ESI should be at a non-digit (separator). Skip delimiters until '-' found,
    ; then skip that '-' so we are at coins token.
LP_SkipToNextSep1:
    mov al, [esi]
    cmp al, 0
    je LP_NoFile
    cmp al, '-'
    je LP_AfterSep1
    inc esi
    jmp LP_SkipToNextSep1
LP_AfterSep1:
    inc esi  ; skip '-'

    ; 3. Parse coins
    call ParseNumber
    mov savedCoins, eax

    ; Skip delimiter
LP_SkipToNextSep2:
    mov al, [esi]
    cmp al, 0
    je LP_DoneParsing
    cmp al, '-'
    je LP_AfterSep2
    inc esi
    jmp LP_SkipToNextSep2
LP_AfterSep2:
    inc esi

    ; 4. Parse score
    call ParseNumber
    mov savedScore, eax

    ; Skip delimiter
LP_SkipToNextSep3:
    mov al, [esi]
    cmp al, 0
    je LP_DoneParsing
    cmp al, '-'
    je LP_AfterSep3
    inc esi
    jmp LP_SkipToNextSep3
LP_AfterSep3:
    inc esi

    ; 5. Parse time
    call ParseNumber
    mov savedTime, eax

    ; Skip delimiter
LP_SkipToNextSep4:
    mov al, [esi]
    cmp al, 0
    je LP_DoneParsing
    cmp al, '-'
    je LP_AfterSep4
    inc esi
    jmp LP_SkipToNextSep4
LP_AfterSep4:
    inc esi

    ; 6. Parse lives
    call ParseNumber
    mov savedLives, eax

    ; mark found
    mov hasSavedGame, 1

LP_DoneParsing:
    ret

LP_NoFile:
    ret
LoadProgress ENDP


; Helper: Parse number from ESI, return in EAX
ParseNumber PROC USES ebx edx
    mov eax, 0
    mov ebx, 10
    
PN_Loop:
    movzx edx, byte ptr [esi]
    cmp dl, '0'
    jb PN_Done
    cmp dl, '9'
    ja PN_Done
    
    sub dl, '0'
    imul eax, ebx
    add eax, edx
    inc esi
    jmp PN_Loop
    
PN_Done:
    ret
ParseNumber ENDP

ParseLevelOrNumber PROC USES ebx ecx edx
    ; peek first char
    movzx edx, byte ptr [esi]
    cmp dl, 'L'
    je PLN_ParseText
    cmp dl, 'l'
    je PLN_ParseText
    ; otherwise parse numeric
    call ParseNumber
    ret

PLN_ParseText:
    ; parse pattern like "Level2Part1" (extract Level number and Part number)
    ; skip until first digit (level digit)
    PLN_FindLevelDigit:
        movzx edx, byte ptr [esi]
        cmp dl, '0'
        jb PLN_Inc1
        cmp dl, '9'
        ja PLN_Inc1
        jmp PLN_GotLevelDigit
    PLN_Inc1:
        inc esi
        jmp PLN_FindLevelDigit

PLN_GotLevelDigit:
    ; parse level number
    call ParseNumber
    mov ebx, eax        ; ebx = levelNum

    ; now find 'P' or 'p' (Part) or next digit for part
    PLN_FindPartChar:
        movzx edx, byte ptr [esi]
        cmp dl, 'P'
        je PLN_SkipP
        cmp dl, 'p'
        je PLN_SkipP
        cmp dl, '0'
        jb PLN_Inc2
        cmp dl, '9'
        ja PLN_Inc2
        ; it's a digit so parse part
        jmp PLN_ParsePartDigits
    PLN_Inc2:
        inc esi
        jmp PLN_FindPartChar

    PLN_SkipP:
        inc esi
        jmp PLN_ParsePartDigits

    PLN_ParsePartDigits:
        call ParseNumber
        mov ecx, eax        ; ecx = partNum

        ; compute globalPart = (levelNum - 1) * 3 + partNum
        mov eax, ebx
        dec eax
        imul eax, 3
        add eax, ecx
        ret
ParseLevelOrNumber ENDP
; =================================================
; COPY SAVED NAME TO PLAYERNAME
; =================================================
CopySavedName PROC USES eax ecx esi edi
    ; Clear playerName
    mov edi, OFFSET playerName
    mov ecx, NAME_SIZE
    mov al, 0
    rep stosb
    
    ; Copy from progressBuffer until '-'
    mov esi, OFFSET progressBuffer
    mov edi, OFFSET playerName
    
CSN_Loop:
    mov al, [esi]
    cmp al, 0
    je CSN_Done
    cmp al, '-'
    je CSN_Done
    mov [edi], al
    inc esi
    inc edi
    jmp CSN_Loop
    
CSN_Done:
    ret
CopySavedName ENDP

; =================================================
; CONTINUE GAME (Skip name input, use saved state)
; =================================================
ContinueGame PROC
    call Clrscr
    
    ; Load assets if needed (same as PlayGame)
    cmp pauseSize, 0
    jne CG_AssetsReady
    
    mov edx, OFFSET pauseFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je CG_AssetsReady
    mov ebx, eax
    mov edx, OFFSET pauseBuffer
    mov ecx, SIZEOF pauseBuffer
    call ReadFromFile
    mov pauseSize, eax
    mov eax, ebx
    call CloseFile

    mov edx, OFFSET gameOverFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je CG_SkipGO
    mov ebx, eax
    mov edx, OFFSET gameOverBuffer
    mov ecx, SIZEOF gameOverBuffer
    call ReadFromFile
    mov gameOverSize, eax
    mov eax, ebx
    call CloseFile
CG_SkipGO:
    mov edx, OFFSET victoryFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je CG_SkipVic
    mov ebx, eax
    mov edx, OFFSET victoryBuffer
    mov ecx, SIZEOF victoryBuffer
    call ReadFromFile
    mov victorySize, eax
    mov eax, ebx
    call CloseFile
CG_SkipVic:
    mov edx, OFFSET secretRoomFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je CG_SkipSec
    mov ebx, eax
    mov edx, OFFSET secretBuffer
    mov ecx, SIZEOF secretBuffer
    call ReadFromFile
    mov secretSize, eax
    mov eax, ebx
    call CloseFile
    call CalcSecretPitch
CG_SkipSec:

CG_AssetsReady:
    ; Don't reset - use loaded values
    mov levelTheme, THEME_SKY
    mov currentBgColor, SKY_BG_COLOR
    
    mov inSecretRoom, 0
    mov secretRoomUsed, 0
    mov isJumping, 0
    mov canExtendJump, 0
    mov magnetEnabled, 0

    call LoadCurrentLevel
    cmp eax, 0
    je CG_FileError
    
    call DrawFullMap

; Game loop (same as PlayGame)
CG_GameLoop:
    call UpdateGameTimer
    call UpdateHUD
    call UpdateMagnetDisplay
    call CheckSpecialTiles
    
    cmp inSecretRoom, 1
    je CG_SkipLava
    call CheckLavaCollision
CG_SkipLava:

    cmp magnetEnabled, 1
    jne CG_SkipMag
    call ApplyMagnetEffect
CG_SkipMag:

    cmp inSecretRoom, 1
    je CG_SkipBossUpd
    cmp bossAlive, 1
    jne CG_SkipBossUpd
    call CheckBossActivation
    call UpdateBoss
    call UpdateFireballs
    call CheckFireballCollision
CG_SkipBossUpd:

    mov dl, marioX
    mov dh, marioY
    call Gotoxy
    mov eax, blue
    shl eax, 4
    add eax, 12
    call SetTextColor
    mov al, 'M'
    call WriteChar

    mov eax, 33
    call Delay

    mov al, inputChar
    mov prevInputChar, al
    mov inputChar, 0
    call ReadKey
    jz CG_NoKey
    mov inputChar, al
CG_NoKey:
    cmp inputChar, 'm'
    je CG_ToggleM
    cmp inputChar, 'M'
    je CG_ToggleM
    jmp CG_Physics
CG_ToggleM:
    xor magnetEnabled, 1

CG_Physics:
    mov dl, marioX
    mov dh, marioY
    call Gotoxy
    movzx eax, currentBgColor
    shl eax, 4
    call SetTextColor
    mov al, ' '
    call WriteChar

    call UpdatePhysics
    
    cmp inSecretRoom, 1
    je CG_SkipGoomba
    call UpdateGoombas
    call CheckGoombaCollision
CG_SkipGoomba:

    cmp inSecretRoom, 1
    je CG_SkipBossCol
    cmp bossAlive, 1
    jne CG_SkipBossCol
    call CheckBossCollision
CG_SkipBossCol:

    cmp lives, 0
    je CG_Return

    jmp CG_GameLoop

CG_FileError:
    mov edx, OFFSET errFileNotFound
    call WriteString
    call ReadChar
    ret

CG_Return:
    ret
ContinueGame ENDP

; =================================================
; SHOW GAME TITLE (5 Seconds, Blue Sky)
; =================================================
; =================================================
; SHOW GAME TITLE SCREEN (FIXED)
; =================================================
ShowGameTitle PROC USES eax ebx ecx edx esi
    call Clrscr
    
    ; 1. Load the Title File
    mov edx, OFFSET titleFile
    call OpenInputFile
    cmp eax, INVALID_HANDLE_VALUE
    je TitleError
    mov ebx, eax
    mov edx, OFFSET titleBuffer
    mov ecx, SIZEOF titleBuffer
    call ReadFromFile
    mov titleSize, eax
    mov eax, ebx
    call CloseFile

    ; 2. Render Loop
    mov esi, OFFSET titleBuffer
    mov ecx, titleSize
    mov dword ptr row, 0
    mov dword ptr col, 0

RenderTitleLoop:
    cmp ecx, 0
    je TitleWait

    mov al, [esi]
    
    ; --- Handle Newlines ---
    cmp al, 0Dh
    je TitleSkip
    cmp al, 0Ah
    je TitleNL

    ; --- COLOR & CHARACTER LOGIC ---
    
    ; 1. Check for Yellow Border (#)
    cmp al, '#'
    je DrawYellow

    ; 2. Check for Sky Space
    cmp al, ' '
    je DrawSky

    cmp al, '/'
    je DrawTextWhite
    cmp al, '\'
    je DrawTextWhite
    cmp al, '|'
    je DrawTextWhite
    cmp al, '_'
    je DrawTextWhite
    cmp al, '-'
    je DrawTextWhite

    ; 4. Check for Capital Letters (A-Z) -> White on Blue
    cmp al, 'A'
    jb CheckNumbers
    cmp al, 'Z'
    jbe DrawTextWhite

    ; 5. Check for Mario Logo Numbers (1-7)
CheckNumbers:
    cmp al, '1'
    jb DrawDefault ; If < 1, print as is
    cmp al, '7'
    ja DrawDefault ; If > 7, print as is

    ; LOGIC: Convert '1'-'7' to Block Characters
    ; We use the mapTable you defined in .data
    sub al, '0'            ; Convert ASCII '1' to number 1
    movzx ebx, al
    mov al, mapTable[ebx]  ; Get the shape (219, 201, etc.)
    
    ; Color: Light Green (10) on Light Blue (9)
    mov bl, 10
    mov bh, 9
    jmp DoPrint

DrawYellow:
    ; Yellow (14) on Yellow (14) -> Solid Block
    mov bl, 14
    mov bh, 14
    mov al, 219
    jmp DoPrint

DrawSky:
    ; Light Blue (9) on Light Blue (9) -> Solid Sky
    mov bl, 9
    mov bh, 9
    mov al, ' ' ; Just a space
    jmp DoPrint

DrawTextWhite:
    ; White (15) on Light Blue (9)
    mov bl, 15
    mov bh, 9
    ; AL already holds the char (A, B, /, \, etc.)
    jmp DoPrint

DrawDefault:
    ; Fallback: White on Blue
    mov bl, 15
    mov bh, 9
    jmp DoPrint

DoPrint:
    ; Combine Foreground (BL) and Background (BH)
    push eax       ; Save Char
    movzx eax, bl  ; Foreground
    movzx ebx, bh  ; Background
    shl ebx, 4     ; Shift BG to high nibble
    add eax, ebx   ; Combine
    call SetTextColor
    
    ; Move Cursor
    mov dl, byte ptr col
    mov dh, byte ptr row
    call Gotoxy
    
    ; Restore Char and Print
    pop eax
    call WriteChar
    
    inc dword ptr col
    jmp TitleNext

TitleNL:
    inc dword ptr row
    mov dword ptr col, 0
    jmp TitleNext

TitleSkip:
    ; Skip CR
    
TitleNext:
    inc esi
    dec ecx
    jmp RenderTitleLoop

TitleWait:
    ; 3. Wait 3 Seconds
    mov eax,  3000
    call Delay

    mov eax, white + (black * 16)
    call SetTextColor
    call Clrscr ; Per se Screen ko blue kr do
    ret

TitleError:
    ret
ShowGameTitle ENDP
END main