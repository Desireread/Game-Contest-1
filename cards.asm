; Code for poker game

;Code to initialize file
.386
.model flat, stdcall
Include Irvine32.inc

;__________________________________________SHUFFLE____________________________________________
;Macro to randomly assign nunCards amount of cards to a given deck
shuffle MACRO givenDeck, numCards
  LOCAL addCards                                  ;Searched  "how to use loops inside of a macro irvine"
  mov ecx, 0                                      ;Start at 0 cards in the deck
  call Randomize                                  ;Randomly get key of the next address (Pg.164)
  addCards:
    
    mov eax, deckCount                              ;Load the amount of cards in deck into eax
    call RandomRange                                ;Get a random card based on the number of cards in deck

    mov placeHolder, eax                            ;Kepp the element index in placeHolder
    imul eax, 4                                     ;Multiple eax by 4 to get the location address of the card
    mov esi, OFFSET deck                           ;Load the first byte of deck into esi (pg. 118)
    add esi, eax                                   ;Add the index of the random card to eax to get the proper address
    mov ebx, [esi]                                 ;Load the card into ebx
  
    mov count, ecx                                   ;Save ecx in count
    removeCards deck, placeHolder, deckCount                           ;Remove the card from deck

    mov ecx, count
    mov esi, OFFSET givenDeck                               ;Load the address of the first byte of givenDeck into esi
    mov eax, ecx                                            ;Load the index the random card needs to be inserted at into eax
    imul eax, 4                                             ;Multiply eax by 4 to get the starting byte address 
    add esi, eax                                            ;add the starting byte address to the address of te first byte in the given deck to get the address of the index where the random card will be placed
    mov [esi], ebx                                          ;Mov the random card into the proper address

    inc ecx                           ;The number of cards in givenDeck has increased                  
    dec deckCount                     ;The number of cards in deck has decreased
    cmp ecx, numCards                 ;Check if number of cards in givenDeck has reached the number of cards it needs to load
    jl addCards                                 ;Repeat loop if not
    
ENDM

;_______________________________________REMOVECARDS__________________________________________________________
;Macro to delete a card from a deck
removeCards MACRO givenDeck, addr, size        ;Define the macro
  LOCAL delete, stop
  mov esi, OFFSET givenDeck              ;Load the first byte address of givenDeck
  mov eax, addr
  imul eax, 4
  add esi, eax                           ;Get the first byte address of teh starting index

  mov ecx, addr
  delete: 
    cmp ecx, size                         ;Check if the current element is the last one
    je stop                               ;If element is the last one on the deck, jmp to stop

    mov edx, [esi+4]                    ;Load the next element into card
    mov [esi], edx                      ;Load the next element into the current element
    add esi, 4                           ;Add to get to the next element
    inc ecx                              ;increase the index we are at
    jmp delete                           ;Jump back to the beginning of the loop

  stop:
    mov DWORD PTR [esi], 0           ;Assign an empty value to the last element

ENDM

;________________________________DISPLAY_________________________________________________
display MACRO player, card, total
  LOCAL lessThanTen, ten, letter, ace, queen, king, jack, class, club, heart, spade, end
  mov edx, OFFSET player             ;Print out which player we are displaying the card for
  call WriteString
  
  mov esi, OFFSET card               ;Load the card address into esi
  mov al, [esi]
  cmp al, "0"                        ;Check if the card is 1-9
  je lessThanTen

  cmp al, "1"                        ;Check if card is 10
  je ten
  jmp letter                         ;Card is letter otherwise
  
  lessThanTen:  
    inc esi                          ;increase esi to read the number
    mov al, [esi]
    call WriteChar                   ;print the number to the screen
    sub al, '0'
    movzx eax, al
    add total, eax
    jmp class                        ;Jump to determine class

  ten:
    inc esi                          ;increase esi to start at class
    mov edx, OFFSET tenOutput        
    call WriteString                 ;Print ten to screen
    add total, 10
    jmp class                        ;Jump to determine class

  letter:                             
    cmp al, "a"                      ;Check if card is ace
    je ace
    
    cmp al, "q"                      ;Cehck if card is queen
    je queen

    cmp al, "k"                      ;Check if card is king
    je king

    inc esi                          ;Mov esi pointer to next char to determine if it is joker or jack
    cmp BYTE PTR [esi], "o"
    jne jack                         


    mov edx, OFFSET jokerOutput      ;Output jokerOutput
    jmp end                          ;Jump to end

    ace:
      mov edx, OFFSET aceOutput      ;output ace
      call WriteString
      mov aceEncountered, 1
      jmp class

    queen:
      mov edx, OFFSET queenOutput    ;output queen
      call WriteString
      add total, 10
      jmp class

    king:  
      mov edx, OFFSET kingOutput     ;output king
      call WriteString
      add total, 10
      jmp class

    jack:
      mov edx, OFFSET jackOutput    ;output jack
      call WriteString
      dec esi                       ;decrease esi to check class
      add total, 10
      jmp class                     

    class:
      inc esi                       ;increase esi to check class
      mov al, [esi]
      cmp al, "h"                   ;Check if card is heart
      je heart
  
      cmp al, "c"                   ;Check if card is club
      je club

      cmp al, "s"                   ;Check if card is spade
      je spade

      mov edx, OFFSET diamonds      ;Card is diamond
      jmp end

    heart:
        mov edx, OFFSET hearts      ;Card is heart
        jmp end

    club:
        mov edx, OFFSET clubs       ;Card is clubs
        jmp end

    spade:
        mov edx, OFFSET spades      ;Card is spades
        jmp end

    end:
      call WriteString              ;Print out card class
      call crlf
      
ENDM

deal MACRO givenDeck, deckSize
  mov eax, deckCount
  call RandomRange                                          ;Get a random card from deck
  mov placeHolder, eax
  imul eax, 4
  mov esi, OFFSET deck
  add esi, eax
  mov ebx, [esi]

  dec deckCount
  removeCards deck, placeHolder, deckCount                           ;Remove the card from deck

  mov esi, OFFSET givenDeck                    ;Get first availiable index
  mov eax, deckSize
  imul eax, 4
  add esi, eax

  mov [esi], ebx                              ;insert card at first aviliable index
  inc deckSize                                ;increase size of given deck
  
ENDM


;___________________________________________DATA________________________________________________
.data
; Create list containing cards
deck BYTE "01h0","02h0","03h0","04h0","05h0","06h0"
     BYTE "07h0","08h0","09h0","10h0","jh00","qh00","kh00"
     BYTE "0ah0","01d0","02d0","03d0","04d0","05d0","06d0"
     BYTE "07d0","08d0","09d0","10d0","jd00","qd00","kd00"
     BYTE "ad00","01c0","02c0","03c0","04c0","05c0","06c0","07c0"
     BYTE "08c0","09c0","10c0","jc00","qc00","kc00","ac00","01s0"
     BYTE "02s0","03s0","04s0","05s0","06s0","07s0","08s0","09s0"     
     BYTE "10s0","js00","qs00","ks00","as00"
     BYTE "jok0","jok0"
deckCount DWORD 54
playerDeck BYTE 54*4 DUP(?)
; Create list for computer deck
compDeck BYTE 54*4 DUP(?)
warDeck BYTE 8*4 DUP(?)

playerWins BYTE "You have won this round!",0
compWins BYTE "Computer has won this round!",0
bPrompt BYTE "Which game do you want to play?",0
opt1 BYTE "1. I Declare War",0
opt2 BYTE "2. BlackJack",0
nextRound BYTE "Play another round (Y/N)? ", 0
consoleStart BYTE "========================  CARD GAMES   ========================",0
invalidInput BYTE "That is an invalid input.", 0

pGame BYTE "Player wins the game!", 0
cGame BYTE "Computer wins the game!",0
tGame BYTE "It's a tie!",0

pHas BYTE "Player has ", 0
cHas BYTE "Computer has ",0

tenOutput BYTE "10", 0
aceOutput BYTE "ace", 0
queenOutput BYTE "queen", 0
kingOutput BYTE "king", 0
jackOutput BYTE "jack", 0
jokerOutput BYTE "joker", 0


placeHolder DWORD 0
playerDeckCount DWORD 0
compDeckCount DWORD 0
count DWORD 0
card DWORD ?
playerCard DWORD ?
compCard DWORD ?
response DWORD ?
buffer BYTE 50 DUP(?)
hearts BYTE " of hearts", 0
spades BYTE " of spades", 0
diamonds BYTE " of diamond",0
clubs BYTE " of clubs",0

playerTotal DWORD 0
compTotal DWORD 0
aceEncountered DWORD 0
acePrompt BYTE "You have an ace. Do you want it to count as 1 or 11? ",0
aceOne BYTE "Your ace will count as 1.", 0
aceEleven BYTE "Your ace will count as 11.", 0


playerPlayPrompt BYTE "Would you like to hit (H) or stand (S)? ",0
playerBust BYTE "Opps! It seems you've busted", 0
playerStand BYTE "You have chosen to stand. It's the computer's turn", 0
deckReset BYTE 54*4 DUP(?)
deckSave BYTE 54*4 DUP(?)
playerChoice BYTE "Choice: ",0
exitGame BYTE "3. Exit", 0
.code
;_________________________________START_________________________________________________________
main PROC
  gameChoice:
    mov edx, OFFSET consoleStart
    call WriteString
    call crlf
    mov edx, OFFSET bPrompt
    call WriteString
    call crlf
    mov edx, OFFSET opt1
    call WriteString
    call crlf
    mov edx, OFFSET opt2
    call WriteString
    call crlf
    mov edx,OFFSET exitGame
    call WriteString
    call crlf
    mov edx, OFFSET playerChoice
    call WriteString
    mov edx, OFFSET buffer
    call ReadInt
  
    cmp eax, 1                           ;Player chooses I Declare war
    je iDeclareWar
  
    cmp eax, 2                           ;Player chooses 
    je blackjack                    

    cmp eax, 3
    je endGame
  
    jmp invalid                                        ;Player makes invalid choice

  ;_____________________________________________I DECLARE WAR_______________________________________________________________
  iDeclareWar:
    ;Save deck 
      mov esi, OFFSET deck                           ;Save the deck
      mov edi, OFFSET deckSave
      mov ecx, SIZEOF deck
      cld
      rep movsb
    
    shuffle playerDeck, 26                           ;Shuffle 26 cards into playerDeck         
    shuffle compDeck, 26                             ;Shuffle 26 cards into computer deck
    
    mov playerDeckCount, 26                          ;Set playerCount to 26
    mov compDeckCount, 26
    
    gameLoop:
      call crlf
      mov esi, OFFSET playerDeck                           ;Set playerCard
      mov ebx, [esi]                                     
      mov playerCard, ebx                                  
      removeCards playerDeck, 0, playerDeckCount           ;Remove card from player deck
      dec playerDeckCount
      display pHas, playerCard, playerTotal                             ;display player card
    
      mov esi, OFFSET compDeck                           ;Set compCard
      mov ebx, [esi]
      mov compCard, ebx
      removeCards compDeck, 0, compDeckCount        ;Remove card from computer deck
      dec compDeckCount
      display cHas, compCard, compTotal                            ;display the computer card
    
      call compare                                      ;Determine who wins
      call crlf
      mov edx, OFFSET nextRound                                  ;Prompt player to see if they want to play the next round
      call WriteString
      mov edx, OFFSET buffer                              ;Take in input
      call ReadString
      cmp BYTE PTR [buffer], "Y"
      je gameLoop                                         ;Jmp to beginning of loop of player wants to continue game
    
      mov ebx, compDeckCount
      cmp playerDeckCount, ebx                  ;Check which deck has more cards
      ja pWins                                            ;Player wins if its deck has more
      jb cWins                                            ;Computer loses if player deck has less
    
      mov edx, OFFSET tGame                                      ;Tie output if decks are the same amount
      call WriteString                                   
      call crlf
      jmp endWar
      
      pWins:                                              ;PLayers wins output
        mov edx, OFFSET pGame  
        call WriteString
        call crlf
        jmp endWar
    
      cWins:                                               ;computer wins output
        mov edx, OFFSET cGame
        call WriteString
        call crlf
        jmp endWar

    endWar:
      call reset
      jmp gameChoice


;___________________________________________________BLACKJACK____________________________________________________________________________________
  blackjack:
    mov esi, OFFSET deck                           ;Save the deck
    mov edi, OFFSET deckSave
    mov ecx, SIZEOF deck
    cld
    rep movsb


    dec deckCount
    removeCards deck, deckCount, deckCount        ;Remove jokers(last 2 cards) from the main deck
    dec deckCount
    removeCards deck, deckCount, deckCount
    

    shuffle playerDeck, 2                           ;Shuffle 2 cards into playerDeck         
    shuffle compDeck, 2                             ;Shuffle 2 cards into playerDeck

    call crlf
    mov playerDeckCount, 2
    mov compDeckCount, 2

    ; Display player cards
    displayPlayerCards:
    mov ecx, playerDeckCount
    mov esi, OFFSET playerDeck                           
    displayPlayerCardsLoop:
      mov ebx , [esi]       
      mov playerCard, ebx
  
      push esi                                                      ;Preserve esi
      display pHas, playerCard, playerTotal                             ;display player card
      pop esi
      
      add esi, 4
      dec ecx
      cmp ecx, 0
      jg displayPlayerCardsLoop

      cmp playerTotal, 21
      jg bust

    call crlf
    cmp aceEncountered, 1                                        ;Check if player pulled an ace

    jne noAce
    call playerAceDecision
    mov aceEncountered, 0
    call crlf

    noAce:

    mov edx, OFFSET pHas                                              ;Display player total
    call WriteString  
    mov eax, playerTotal
    call WriteInt
    call crlf

    ;display computer card
    call crlf
    mov esi, OFFSET compDeck
    mov ebx, [esi]
    mov compCard, ebx
    display cHas, compCard, compTotal
    
    mov edx, OFFSET cHas                                              ;Display player total
    call WriteString  
    mov eax, compTotal
    call WriteInt

    call crlf
    playerTurn:
      call crlf
      mov edx, OFFSET playerPlayPrompt            ;Prompt player to hit or stand
      call WriteString
  
      mov edx, OFFSET buffer
      mov ecx, SIZEOF buffer
      call ReadString
  
      cmp BYTE PTR [buffer], "H"
      je hit
      cmp BYTE PTR [buffer], "h"
      je hit
  
      cmp BYTE PTR [buffer], "S"
      je stand
      cmp BYTE PTR [buffer],"s"
      je stand

      hit:                                  
        mov playerTotal, 0
        mov compTotal, 0
        deal playerDeck, playerDeckCount                  ;add card to player deck and update total
        jmp displayPlayerCards
        
      stand:                                  ;Player chooses to stand, end player turn
        call crlf
        mov edx, OFFSET playerStand
        call WriteString                       
        jmp compTurn
  
      bust:                                    ;Player busts, end player turn
        call crlf  
        mov edx, OFFSET playerBust
        call WriteString
        call crlf
        jmp playerLoses

      compTurn:

        cmp compTotal, 17
        jae determineWinner
        call dealerTurn
        jmp compTurn

      determineWinner:
        cmp playerTotal, 21
        ja playerLoses

        cmp compTotal, 21
        ja compLoses
    
        mov eax, compTotal
        cmp playerTotal, eax
        ja compLoses
        jb playerLoses

        mov edx, OFFSET tGame
        call WriteString
        jmp endBlackjack
        
      playerLoses:
        mov edx, OFFSET compWins              ;Print player wins to concole
        call WriteString
        jmp endBlackjack

      compLoses:
        mov edx, OFFSET playerWins              ;Print player wins to concole
        call WriteString
        jmp endBlackjack

      endBlackJack:                                                ;Reset game and prompt for another round
        call reset
        call crlf
        call crlf
        mov edx, OFFSET nextRound                                  ;Prompt player to see if they want to play the next round
        call WriteString
        mov edx, OFFSET buffer                              ;Take in input
        mov ecx, SIZEOF buffer
        call ReadString
        cmp BYTE PTR [buffer], "Y"

        je blackjack
        jmp gameChoice
  
  invalid:
    mov edx, OFFSET invalidInput
    call WriteString
    jmp gameChoice                                      ;Let player rechoose
  endGame:
    exit
main ENDP



;_________________________________________________________COMPARE___________________________________________________
;Zero flag is set if player wins, cleared if computer wins
compare PROC
  mov esi, OFFSET playerCard                      ;Load player card
  mov al, [esi]

  call IsDigit                                    ;Check if playerCard is 1-10
  jz playerHasNumber  

  jmp playerHasCharacter                          ;Else playercard is above 10

  playerHasNumber:                                  ;player has card 1-10
      mov ah, al                                    ;Save first character of playerCard in bl
      mov ebx, OFFSET compCard                      ;Load computer card into eax
      mov al, [ebx]                                 ;Load first character of computer card into al

      call IsDigit                                  ;test if computer card is also 1-10
      jnz computerBigger                              ;Computer wins if it doesnt have a number card
      
      cmp ah, "1"                                     ;Check if player has 10
      je p1                                             ;Jump to p1 if so, else jump to p0
      jmp p0
      
      p0:
         
          cmp al, "1"                                 ;Check if computer has a 10
          je computerBigger                                     ;If so computer wins
  
          inc esi                                   ;Go to the next characters
          inc ebx
          mov ah, [esi]
          mov al, [ebx]
          cmp ah, al                                ;Check which card wins
          ja playerBigger                             ;Player wins if it has the higher card  
          jb computerBigger                               ;Computer wins if it has the higher card
          jmp war                                 ;Cards are equal, war is called


      p1:                                          ;Player has a 10
        cmp al,"1"                                   ;Check if computer has a 10
        jb playerBigger                                ;Player wins if computer doesnt have a 10 else, theyre equal
      
        jmp war
          
        
      

  playerHasCharacter:                                
      mov ah, al                                    ;Save first character of playerCard in ah
      mov ebx, OFFSET compCard                      ;Load computer card into eax
      mov al, [ebx]                                 ;Load first character of computer card into al

      call IsDigit                                  ;test if computer card is also 1-10
      jz playerBigger                               ;Jump to playerWins if computer card is 1-10

      cmp ah, "j"
      je j

      cmp ah, "q"
      je q

      cmp ah, "k"
      je k

      cmp ah, "a"
      je a
      
      j:                          ;Player could be joker or jack
        cmp al, "j"
        inc esi
        inc ebx
        mov ah,[esi]
        mov al, [ebx]
        cmp ah, al  
        je war

        cmp ah, "o"                  ;Test if player is joker
        je playerBigger              ;if so, player wins

        jmp computerBigger

      q:
        cmp al, "q"                  ;Test if computer is also a queen
        je war

        cmp al, "k"                  ;computer wins if it is king or ace (k>q, a)
        je computerBigger

        cmp al, "a"                
        je computerBigger

        inc ebx                      ;Test if computer is a joker
        mov al,[ebx]
        cmp al, "o"
        je computerBigger            ;if so, computer wins
        jmp playerBigger

      k:
        cmp al, "k"                      ;test if computer is also king
        je war

        cmp al, "a"                      ;Test is computer is bigger
        je computerBigger
        cmp al, "j"
        jne playerBigger

       

        inc ebx                         ;Test if computer is joker
        mov al,[ebx]  
        cmp al, "o"
        je computerBigger
        jmp playerBigger

      a:
        cmp al, "a"                    ;Test if computer is also ace
        je war

        cmp al, "j"                    ;Test if computer might be joker
        jne playerBigger

        inc ebx                        ;Test if computer is joker
        mov al,[ebx]
        cmp al, "o"
        je computerBigger
        jmp playerBigger
        
    
    playerBigger:                    
      mov edx, OFFSET playerWins              ;Print player wins to concole
      call WriteString
      mov esi, OFFSET playerDeck
      mov eax, playerDeckCount                ;Load cards into playerDeck
      imul eax, 4
      add esi, eax
      mov ebx, playerCard
      mov [esi], ebx
      mov ebx, compCard
      mov [esi+4], ebx
      add playerDeckCount, 2                  ;increase playerDeck size
  
      xor eax,eax                                    ;Operation to tell war function player wins (ZF =1)
      jmp endComparison

    computerBigger:
      mov edx, OFFSET compWins                        ;Print computer wins
      call WriteString
      mov esi, OFFSET compDeck                        ;Add cards to cmoputer deck
      mov eax, compDeckCount
      imul eax, 4
      add esi, eax
      mov ebx, playerCard  
      mov [esi], ebx
      mov ebx, compCard
      mov [esi+4], ebx
      add compDeckCount, 2                           ;increase computer deck count size
    
      or eax, 1                                     ;Operation to tell war function computer wins  (ZF = 0)  
      jmp endComparison
    war:
      call warDeclared
    endComparison:
    RET
compare ENDP 

;___________________________________________WARDECLARED___________________________________________________
warDeclared PROC
  mov esi, OFFSET warDeck
  mov ebx, playerCard
  mov [esi], ebx
  mov ebx, compCard
  mov [esi+4], ebx
  ;Load next 3 cards from playerDeck into warDeck
  mov count, 2
  playerWar:
    mov esi, OFFSET playerDeck                      ;Get first element of player Deck
    mov ebx, [esi]                                  ;Load the element into ebx
    mov esi, OFFSET warDeck                         ;Get first index of warDeck
    mov eax, count                                  ;
    imul eax, 4
    add esi, eax
    mov [esi], ebx                                  ;Load the first card from playerDeck into warDeck
    removeCards playerDeck, 0, playerDeckCount      ;Remove the card from playerDeck
    dec playerDeckCount                             ;decrease the amount of cards in playerDeck
    inc count                                       ;increase the number of cards in warDeck
    cmp count, 5                                    ;If count is 5, player has placed 3 cards, continue to computer
    jl playerWar                                    ;Else repeat loop

  ;Load card into playerCard
  mov esi, OFFSET playerDeck                      ;Get first element of player Deck
  mov ebx, [esi]                                    
  mov playerCard, ebx                           ;Load the element into playerCard
  removeCards playerDeck, 0, playerDeckCount      ;Delete card from playerDeck

  compWar:
    mov esi, OFFSET compDeck                      ;Get first element of computer Deck
    mov ebx, [esi]                                ;Load the element into ebx
    mov esi, OFFSET warDeck 
    mov eax, count
    imul eax, 4
    add esi, eax
    mov [esi], ebx
    removeCards compDeck, 0, compDeckCount
    dec compDeckCount
    inc count
    cmp count, 8
    jl compWar

  mov esi, OFFSET compDeck                      ;Get first element of computer Deck
  mov ebx, [esi]
  mov compCard, ebx
  removeCards compDeck, 0, compDeckCount

  call compare                                   ;Compare new cards
  jz playerW
  jnz compW

  mov count, 0
  playerW:
    mov esi, OFFSET playerDeck                  ;Load playerDeck address into esi
    mov eax, playerDeckCount
    imul eax, 4                                 ;Point to first empty slot
    add esi, eax
    add playerDeckCount, 8                      ;Update playerDeckCount
    jmp load

  compW:
    mov esi, OFFSET compDeck                    ;Load compDeck address into esi
    mov eax, compDeckCount
    imul eax, 4
    add esi, eax                                ;Point to first empty slot
    add compDeckCount, 8                        ;update size of compDeck

  add eax, OFFSET warDeck
  
  load:        
    mov ebx, [eax]                              ;Load cards from war deck into winner deck
    mov [esi], ebx
    add esi, 4
    add eax, 4
    inc count
    cmp count, 8
    jl load
  
  RET
 warDeclared ENDP


playerAceDecision PROC
  cmp playerTotal, 10                    ;Player can choose value of ace if total <=10
  jle choice
  jmp one
  
  choice:                                
    call crlf                            ;User chooses if they want ace to be 11 or 1
    mov edx, OFFSET acePrompt
    call WriteString

    mov edx, OFFSET buffer
    call ReadInt

    cmp eax, 1
    je one

    cmp eax, 11
    je eleven
    jmp choice

    one:                                  ;Ace counts as 1
      mov edx, OFFSET aceOne
      call WriteString
      add playerTotal, 1
      jmp endAce

    eleven:
      mov edx, OFFSET aceEleven            ;ace counts as 11
      call WriteString
      add playerTotal, 11
      jmp endAce

  endAce:
    ret
playerAceDecision ENDP

dealerTurn PROC
  mov compTotal, 0                      ;Clear computer total
  deal compDeck, compDeckCount

  mov esi, OFFSET compDeck

  ;display computer cards                
  mov ecx, 1
  call crlf
  displayCompCards:
    mov eax, 2000
    call Delay
    mov ebx, [esi]
    mov compCard, ebx
    push esi
    display cHas, compCard, compTotal 
    pop esi
    inc ecx
    add esi, 4
    cmp aceEncountered, 1                                      ;Check if there is an Ace
    je cAce              

    jmp nextCard

    cAce:
      cmp compTotal, 10
      ja cTen
      add compTotal, 11
      mov aceEncountered, 0
      jmp nextCard
    cTen:
      add compTotal, 1
      mov aceEncountered, 0
    
    nextCard:
      cmp ecx, compDeckCount
      jl displayCompCards
    

  mov edx, OFFSET cHas
  call WriteString
  mov eax, compTotal
  call WriteInt
  call crlf

  ret
dealerTurn ENDP



reset PROC                                
  mov playerTotal,0                                    ;Reset int values 
  mov compTotal, 0
  mov playerDeckCount, 0
  mov compDeckCount, 0
  mov deckCount, 54

  mov esi, OFFSET deckSave                          ;Reset deck back to original state
  mov edi, OFFSET deck
  mov ecx, SIZEOF deck
  cld
  rep movsb

  mov esi, OFFSET deckReset                          ;Reset playerDeck
  mov edi, OFFSET playerDeck
  mov ecx, SIZEOF playerDeck
  cld
  rep movsb

  mov esi, OFFSET deckReset                          ;Reset computerDeck
  mov edi, OFFSET compDeck
  mov ecx, SIZEOF compDeck
  cld
  rep movsb
  ret
reset ENDP

END main
