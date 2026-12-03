# Game-Contest-1

## How to use

1. Download repository
2. Run Project.sln in Visual Studio
3. Pull up cards.asm
4. Run debugger   
   ![Running debugger](start_debug.png)
5. Type in 1 for "I Declare War", 2 for "Blackjack", or 3 to exit
   ![Options](Option_Screen.png)

###I Declare War
   
1. Program shows player and computer cards. Type Y to continue to next round   
   ![Continue to next Round](next_round.png)
   
2. Repeat 1 & 2 until game is over or you want to quit. Type N to quit
   ![quit game](end_game.png)
   
###Backjack
The Goal of blackjack is to get as close to 21 as possible

1. Program shows player cards, followed by player total, then computer card, followed by their total
   ![option2](2_begin_display.png)

2. Type in H to hit and redisplay player cards with new player total. Note that if you go over 21, your turn automatically ends and computer wins.
3. Type in S to stand. The program will then go through the computer's turn and display the computer's cards, followed by its total, every time the computer draws.
   ![comp_turn](comp_turn.png)
4. Once the computer's turn is over, the winner of the round is determined
   ![choice2](Choice_2.png)
5. Type in Y to continue or N to stop the game
6. Continue from step 5 under "How to use"

## Sources

https://broman.dev/download/Assembly%20Language%20for%20x86%20Processors%207th%20Edition.pdf

Google: Typed "how to use loops inside of a macro irvine"

