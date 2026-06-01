
.section .data 
    seedEntered: .string "Enter configuration seed: "
    easyMode: .string "Would you like to play in easy mode? (y/n) "
    enterGuess: .string "What is your guess? "
    incorrectMessage: .string "Incorrect. "
    UserWonRoundMessage: .string "Double or nothing! Would you like to continue to another round? (y/n) "
    belowMessage: .string "Your guess was below the actual number ...\n"
    aboveMessage: .string "Your guess was above the actual number ...\n"
    finalWinMessage: .string "Congratz! You won %d rounds!\n"
    finalLoseMessage: .string "Game over, you lost :(. The correct answer was %d\n"
    enterInt: .string "%d"
    enterChar: .string " %c"
    # initilize the variables N and M, and the user guess counter.
    n: .quad 10
    m: .quad 5
    userGuessCounter: .quad 0

.section .bss
    intStorage:   .skip 4
    userChoice:   .skip 1

.section .text
.globl main
main:
    subq $8, %rsp
    # extract the values of N and M from the data section and save them in registers for later use.
    movq n, %r12          
    movq $0, %r13        
    movq $0, %rbx      
    # confogure seed asking from the user/
    movq $seedEntered, %rdi
    xorq %rax, %rax
    call printf
    # get the seed from the user and save it.
    movq $enterInt, %rdi
    movq $intStorage, %rsi
    xorq %rax, %rax
    call scanf
    # random number generator with the seed entered by the user.
    movslq intStorage, %r15
    movq %r15, %rdi
    call srand
    # choose easy mode or not.
    movq $easyMode, %rdi
    xorq %rax, %rax
    call printf
    # easy mode or not choice from the user.
    movq $enterChar, %rdi
    movq $userChoice, %rsi
    xorq %rax, %rax
    call scanf
    cmpb $'y', userChoice
    jne  randomize
    # turn on easy mode by setting rbx to 1.
    movq $1, %rbx          

randomize:
    # call random number from 1 to N and save it in %r14 as the target number for the current round.
    call rand
    xorq %rdx, %rdx
    divq %r12
    incq %rdx
    movq %rdx, %r14     

guessLoop:
    # check if the user has used all M attempts, if yes the game is lost.
    movq userGuessCounter, %rax  
    cmpq m, %rax
    je   lostTheGame
    # ask guess from the user.
    movq $enterGuess, %rdi
    xorq %rax, %rax
    call printf
    # get the guess from the user and save it.
    movq $enterInt, %rdi
    movq $intStorage, %rsi
    xorq %rax, %rax
    call scanf  
     # cheack if the user guessed the number correctly, if so jump to win,
     # otherwise print incorrect message and if easy mode is on print a hint.
    movslq intStorage, %rax
    cmpq %r14, %rax
    je   wonRound
    # print incorrect message/
    movq $incorrectMessage, %rdi
    xorq %rax, %rax
    call printf
    # 1 means the user chose to go with easy mode, so we give him a hint after each wrong guess.
    cmpq $1, %rbx
    jne  tryAnotherGuess
    movslq intStorage, %rax
    cmpq %r14, %rax
    jg   GuessTooHigh
    movq $belowMessage, %rdi
    jmp  easyModeHint

GuessTooHigh:
    # the guess was too high, print the hint for the user.
    movq $aboveMessage, %rdi
easyModeHint:
    # print the hint for the user.
    xorq %rax, %rax
    call printf

tryAnotherGuess:
     # userGuessCounter plus ons and jump to the next guess.
    incq userGuessCounter            
    jmp  guessLoop

wonRound:
    # rounds_won++
    incq %r13  
    # ask the user after he won round if they want to continue to another round with double or nothing.
    movq $UserWonRoundMessage, %rdi
    xorq %rax, %rax
    call printf
    movq $enterChar, %rdi
    movq $userChoice, %rsi
    xorq %rax, %rax
    call scanf
    cmpb $'y', userChoice
    jne  finishWithWin
    # double or noting: double the range N and the attempts M, and then start a new game.
    imulq $2, %r12
    imulq $2, %r15
    movq  %r15, %rdi
    call  srand
    jmp   randomize

lostTheGame:
    # lose message if the user couldn't guess the number in M attempts.
    movq $finalLoseMessage, %rdi
    movq %r14, %rsi
    xorq %rax, %rax
    call printf
    jmp  endOfProgram

finishWithWin:
    # final win message.
    movq $finalWinMessage, %rdi
    movq %r13, %rsi
    xorq %rax, %rax
    call printf

endOfProgram:
    # exit the program.
    movq $0, %rax
    addq $8, %rsp
    ret