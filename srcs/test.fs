 \ Copyright 2026 Alvaro Gomes Sobral Barcellos 
 \ 
 
 \ --------------------------------------------------------------------- 
 
 : NOOP ; SEE   
 
 $ 0 $ 1 $ 2 $ 3 $ 4 .S 

 SRI 

 ONOMATOPEA
 
 \ test 
   \ test 
     \ test

    \ there is no return, 

 \ --------------------------------------------------------------------- 
 \ using FALSE is zero 
 
 \ ( w -- f ) ( 0= ) 
 : 0= 
    FALSE = 
    ; SEE   
 
 \ ( w -- f ) ( 0< ) 
 : 0< 
    FALSE < 
    ; SEE   
 
 \ ( w -- f ) ( 0> ) 
 : 0> 
    FALSE SWAP < 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- w ) ( LIT ) 
 : LIT 
    DOCON 
    ; SEE   
 
 \ ( -- a ) ( HERE ) 
 : HERE 
    DP @ 
    ; SEE   
 
 \ ( u -- ) ( ALLOT ) 
 : ALLOT 
    HERE + DP ! 
    ; SEE   SEE
 
 \ ( c -- ) ( C, ) compile a char 
 : C, 
    HERE C! CHAR ALLOT 
    ; SEE   SEE
 
 \ ( w -- ) ( , ) compile a word 
 : ,  
    HERE ! CELL ALLOT 
    ; SEE   
 
 \ ( w1 -- w2 ) ( ALIGNED ) align a address to CELLS 
 : ALIGNED 
    CELL CHAR - >R R@ + R> INVERSE + 
    ; SEE   
 
 \ ( w1 -- w2 ) ( ALIGN ) align to CELLS 
 : ALIGN 
    HERE ALIGNED DP ! 
    ; SEE   
 
 \ ( -- ) ( IMMEDIATE ) makes LATEST defined word IMMEDIATE 
 : IMMEDIATE 
    LATEST @ CELL + DUP @ NAN OR SWAP ! 
    ; SEE   
 
 \ ( -- ) ( [ ) change to EXECUTE mode 
 : [ 
    FALSE STATE ! 
    ; SEE  IMMEDIATE SEE 
 
 \ ( -- ) ( ] ) change to COMPILE mode 
 : ] 
    TRUE STATE ! 
    ; SEE   
 
 \ ( a -- a F ) ( IMMEDIATE? ) verify if a word is a immediate 
 : IMMEDIATE? 
    CELL + @ NAN AND 0# 
    ; SEE   
 
 \ ( a -- a F ) ( EXECUTE? ) verify if executing ANSI EXECUTE is FALSE 
 : EXECUTE? 
    STATE @ FALSE = 
    ; SEE   
 
 \ ( -- ) ( LITERAL ) compiles the value at top of stack 
 : LITERAL 
    LIT LIT , ,  
    ; SEE  IMMEDIATE  
 
 \ USE NOT CLEAR COULD BE: BEGIN WHILE REPEAT 
 
 \ ( -- ) ( RECURSE ) compiles the word been compiled 
 \ there is no return, 
 \ take the xt 
 \ compile to self 
 \ could cause dead loops 
 : RECURSE 
    LIT R> , 
    PIKE @ CELL + CELL + , 
    ; SEE  IMMEDIATE 
 
 \ constants 
 
 \ ( -- 0 ) ( 0 ); SEE   
 : 0 
    SRI $ 0 LITERAL SRI
    ; SEE   
 
 \ ( -- 1 ) ( 1 ); SEE   
 : 1 
    $ 1 LITERAL  
    ; SEE   
 
 \ ( -- 2 ) ( 2 ) ; SEE   
 : 2 
    $ 2 LITERAL
    ; SEE   
 
 \ ( -- 10 ) ( 10 ); SEE   
 : 10 
    $ 10 LITERAL
    ; SEE   
 
 0 1 2 10 

 \ --------------------------------------------------------------------- 
 
 \ ( -- ) ( CODE ), starts native code, ZZZZ 
 : CODE 
 \ enable ASM vocabulary  
    NOOP 
    ; SEE   
 
 \ ( -- ) ( END-CODE ), ends native code, ZZZZ 
 : END-CODE 
 \ disable ASM vocabulary 
    NOOP 
    ; SEE   
 
 \ ( -- ) ( ;CODE ), does a native call ZZZZ 
 : ;CODE 
    NOOP 
    ; SEE   
 
 \ ( w -- ) ( :CODE ), does a native call ZZZZ 
 : ;CODE 
    R> BEHAVE 
    ; SEE   
 
 \ ( w -- ) ( CODE; SEE   ), does a native return ZZZZ 
 \  in RISCV 8067 is jalr zero, 0 (ra) 
 : CODE; SEE   
    $ 8067 , 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \  remember 0x0 is FALSE, ever 
 
 
 \ ( -- a ) ( BEGIN ), mark a backward offset 
 : BEGIN 
    HERE 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( BACK ), goes backward 
 : BACK 
    HERE - , 
    ; SEE   IMMEDIATE 
 
 \ ( a -- ) ( AGAIN ) goes back always 
 : AGAIN 
    LIT BRANCH , 
    BACK 
    ; SEE   IMMEDIATE 
 
 \ ( a -- ) ( UNTIL ) goes back, when TOS is zero 
 : UNTIL 
    LIT ZBRANCH , 
    BACK 
    ; SEE   IMMEDIATE 
 
  strange word 
 \ ( a -- ) ( WHILST ) goes back, when TOS greater than zero 
 : WHILST 
    LIT GBRANCH , 
    BACK 
    ; SEE   IMMEDIATE 
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- a ) ( MARK ) mark a forward offset 
 : MARK 
    HERE FALSE , 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( ENDIF ) resolves a forwad branch 
 : ENDIF 
    HERE OVER - SWAP ! 
    ; SEE   IMMEDIATE 
 
 \ ( -- a ) ( AHEAD ) goes forward 
 : AHEAD 
    LIT BRANCH , 
    MARK 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( IF ) goes forward when TOS = 0 
 : IF 
    LIT ZBRANCH , 
    MARK 
    ; SEE   IMMEDIATE 
 
 \ strange word 
 \ ( -- ) ( UNTO ) goes forward when TOS > 0 
 : UNTO 
    LIT GBRANCH , 
    MARK 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( ELSE ) resolves a IF 
 : ELSE 
    LIT BRANCH , 
    MARK SWAP ENDIF 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( THEN ) ends a IF 
 : THEN 
    ENDIF 
    ; SEE   IMMEDIATE 
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- ) ( WHILE ) goes forward, when TOS is zero 
 : WHILE 
    LIT ZBRANCH , 
    MARK SWAP 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( REPEAT ) goes backward to begin 
 : REPEAT 
    LIT BRANCH , 
    BACK ENDIF 
    ; SEE   IMMEDIATE 
 
 \ ( -- a ) ( AFT ) goes forward, AFTER 
 : AFT 
    DROP 
    LIT BRANCH , 
    MARK HERE SWAP 
    ; SEE   IMMEDIATE 
 
 \ --------------------------------------------------------------------- 
 
 \ ( w1 w2 -- ; SEE   -- w2 w1 ) ( DO ) makes a count up 
 \  limit index DO 
 : DO 
    HERE 
    LIT >R , 
    LIT >R , 
    ; SEE   IMMEDIATE 
 
 
 : do_pass 
    \ counter 
    LIT R> , 
    LIT + , 
    LIT OVER , 
    LIT OVER , 
    LIT = , 
    LIT ZBRANCH , 
    HERE - , 
    ; SEE   IMMEDIATE 
 
 : do_drops 
    LIT DROP , 
    LIT DROP , 
    ; SEE   IMMEDIATE 
 
 \ ( -- ; SEE   w2 w1 -- w2 w1 ) ( LOOP ) 
 : LOOP 
    \  limit 
    LIT R> , 
    \  increment by 1 
    LIT 1 , 
    \  do 
    do_pass 
    ; SEE   IMMEDIATE 
 
 \ ( w -- ; SEE   w2 w1 -- w2 w1 ) ( +LOOP ) 
 : +LOOP 
    \  limit 
    LIT R> , 
    \  increment by value 
    LIT SWAP , 
    \  do 
     DO_PASS 
    ; SEE   IMMEDIATE 
 
 \ ( -- w1 ; SEE   w2 w1 -- w2 w1 ) ( I ) 
 : I 
    LIT R@ , 
    ; SEE   IMMEDIAT 
 
 \ ( -- w3 ; SEE   w4 w3 w2 w1 -- w4 w3 w2 w1 ) ( J ) 
 : J 
    LIT R> , 
    LIT R> , 
    LIT R@ , 
 
    LIT SWAP , 
    LIT >R , 
    LIT SWAP , 
    LIT >R , 
    ; SEE   IMMEDIATE 
 
 \ ( -- ; SEE   w2 w1 -- ) ( LEAVE ) 
 : LEAVE 
    LIT R> , 
    LIT R> , 
    DO_DROPS 
    ; SEE   IMMEDIATE 
 
 \ --------------------------------------------------------------------- 
 
 \ ( w -- ; SEE   -- w ) ( FOR ) make a count down to zero 
 : FOR 
    HERE 
    LIT >R , 
    ; SEE   IMMEDIATE 
 
 \ ( -- ; SEE   w -- w ) ( NEXT ) 
 : NEXT 
    LIT R> , 
    LIT 1 , 
    LIT - , 
    LIT DUP , 
    LIT GBRANCH , 
    LIT DROP , 
    ; SEE   IMMEDIATE 
 
 \ --------------------------------------------------------------------- 
 \  note: each case place a reference into data stack ! 
 \  better order most used options and define a new word as 
 \ 
 \  : case-wherever- ( w -- ) 
 \     \ most frequent first 
 \     DUP 0 EQU IF ... ; SEE   THEN 
 \     DUP 1 EQU IF ... ; SEE   THEN 
 \     DUP 2 EQU IF ... ; SEE   THEN 
 \     DUP 3 EQU IF ... ; SEE   THEN 
 \     \ default 
 \     DROP ... ; SEE   ; 
 
 
 \ ( -- ) ( CASE ) 
 : CASE 
    FALSE 
    ; SEE   
 
 : OF 
    1 + >R 
    LIT OVER , 
    LIT EQU , 
    LIT ZBRANCH , 
    HERE FALSE , 
    DROP R> 
    ; SEE   
 
 : END-OF 
    LIT BRANCH , 
    HERE FALSE , 
    SWAP DUP HERE 
    SWAP - SWAP ! 
    ; SEE   
 
 : END_CASE 
    LIT DROP , 
    DUP FALSE EQU 
    IF DROP ; SEE   
    THEN FALSE
    DO DUP 
    HERE SWAP - SWAP ! 
    LOOP 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- ) ( :ISNAME ) makes a header 
 : :ISNAME
    LATEST @ , 
    HASH , 
    ; SEE   
 
 \ ( -- ) ( :NONAME ) makes a content 
 : :NONAME
    HERE LBRACK 
    ; SEE   
 
 \ ( -- ) ( : ) aka figforth semicolon 
 : :
    \  SAVE HERE, PANIC IF SEMIS NOT FOLLOW ELSEWHERE 
    DP @ PIKE ! 
    \  STAT IS COMPILE 
    LITERAL COMPILE STATE ! 
    \  MAKE A HEADER 
    ISNAME 
    ; SEE   
 
 \ ( -- ) ( ; SEE   ) aka figforth semicolon, is IMMEDIATE 
 : ; SEE   
    \  LOAD LAST, PANIC IF COLON NOT LEAD ELSEWHERE 
    PIKE @ LATEST ! 
    \  STATE IS EXECUTE 
    LITERAL EXECUTE STATE ! 
    \  MAKE A FOOTER 
    LIT ; SEE   , 
    ; SEE   
 
 \ classic djb2 hash algorithm, with XOR, adapted from cdb_hash 
 \ ( c w -- w ) ( DJB2 ) 
 : DJB2 
    DUP DUP + 
    DUP + DUP + 
    DUP + DUP + 
    + XOR 
    ; SEE   
 
 \ crude token consumes a unlimited between spaces 
 \ return the hash of a token word 
 \ ( -- h ) ( HASH ) 
 : HASH 
    \  SKIP SPACES 
    LITERAL BL 
    BEGIN 
    KEY OVER OVER EQU INVERSE 
    UNTIL 
    \  PREPARE DJB2 CONSTANT, ADAPTED FROM CDB_HASH 
    LITERAL 5381 >R 
    \  SCAN SPACES AND DO HASH 
    BEGIN 
    R> DJB2 >R 
    KEY OVER OVER EQU 
    INVERSE UNTIL 
    DROP DROP 
    \  CLEAR HASH HIGH BIT 
    R> LITERAL MASK_IMM AND 
    ; SEE   
 
 \ ( h -- a | 0 ) ( SEE  K ) 0 is not found 
 : SEE  K 
    LATEST 
    \  FIND THE HASH 
    BEGIN 
    @ DUP 
    \  MISSED ? 
    WHILE 
    \  TAKE THE HASH 
    OVER OVER 
    CELL + @ 
    \  MASK IMMEDIATE FLAG 
    LITERAL MASK_IMM AND EQU 
    \  FOUND ? 
    WHILE 
    \  NOT FOUND 
    REPEAT 
    THEN 
    \  LEAVE ONLY THE RESULT 
    SWAP DROP 
    ; SEE   
 
 \ ( -- xt ) ( ' ) tick, return the xt of a 
 : ' 
    HASH SEE  K DUP 
    IF CELL + CELL + 
    ELSE DROP ABORT 
    THEN 
    ; SEE   
 
 \ ( -- ) ( POSTPONE ) compile the xt of a 
 : POSTPONE 
    ' , 
    ; SEE   
 
 \ ( -- ) ( INTERPRET ) 
 : INTERPRET 
    BEGIN 
    \   found and eval ? 
    HASH SEE  K DUP IF 
    \   found 
    IMMEDIATEQ STATE @ INVERSE OR 
        IF EXECUTE ELSE COMPILE THEN 
    \   still not numbers, use $ and hexadecimal 
        ABORT 
    ELSE 
    \   still not numbers, use $ and hexadecimal 
        ABORT 
        THEN 
      NEXT WORD 
    AGAIN 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \  those must be executed 
 : EXECUTE 
 \ ( w1 -- ; SEE   -- w2 ) ( EXECUTE ), execute a in Forth 
    >R 
    ; SEE   
 
 \  those must be compiled 
 : COMPILE 
    , 
    ; SEE   
 
 \  defined by GForth-0.0 
 : PERFORM 
    @ EXECUTE 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ emit one space 
( -- ) 
 : SPACE 
    LITERAL BL EMIT 
    ; SEE   
 
 \ ( u -- ) emits u spaces 
 : SPACES 
    BEGIN DUP 
    WHILE SPACE EMIT 
    1 - 
    REPEAT DROP 
    ; SEE   
 
 \ ( a u -- ) emits u characters from address a, 
 \ return next aligned address 
 : TYPE 
    BEGIN DUP 
    WHILE >R 
    DUP C@ EMIT 
    1 + R> 
    1 - 
    REPEAT DROP 
    1 + 
    ; SEE   
 
 \ ( a -- F) ) valid ascii character ? space to tilde 
 : DOTASCII 
    DUP 
    LITERAL BL SWAP LESS IF 
    LITERAL DEL LESS IF 
    TRUE ; SEE   
    THEN THEN FALSE 
    ; SEE   
 
 : DOCOMMAS 
    LITERAL QU 
    BEGIN KEY 
    DUP WHILE 
    OVER OVER LESS 
    WHILE C, 
    REPEAT 
    C, ALIGN 
    ; SEE   
 
 \ ( a -- a ) emits a asciiz from address a 
 \  returns next address 
 : TYPEZ 
    BEGIN DUP C@ DUP 
    WHILE EMIT 1 + 
    REPEAT DROP 1 + 
    ; SEE   
 
 : DOQUOTES 
    R> TYPEZ >R 
    ; SEE   
 
 \ ( "<ccc>" -- ) compiles asciiz and type it at executing 
 : ." 
    LITERAL DOQUOTES , , DOCOMMAS 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ number> and >number not implemented yet 
 \ only $ and . for hexadecimals 
 
 : HEX 
    $ 16 BASE ! 
    ; SEE   
 
 : DEC 
    $ 10 BASE ! 
    ; SEE   
 
 : OCT 
    $ 8 BASE ! 
    ; SEE   
 
 : BIN 
    $ 2 BASE ! 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- ) ( CREATE ) 
 : CREATE 
    ISNAME LIT LIT , 
    HERE CELL + CELL + , 
    LIT EXIT , 
    LIT EXIT , 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( DOES> ) 
 : DOES> 
    R> LATEST @ CELL + CELL + CELL + CELL + ! 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( BUILDS ) 
 : <BUILDS 
    CREATE 
    ; SEE   
 
 \ ( -- ) ( VARIABLE ) 
 : VARIABLE 
    CREATE 0 , 
    ; SEE   
 
 \ ( w -- ) ( CONSTANT ) 
 : CONSTANT 
    CREATE , DOES @ 
    ; SEE   
 
 \ ( w -- ) ( BUFFER ) 
 : BUFFER 
    CREATE ALLOT 
    ; SEE   
 
 \ ( w -- ) ( ARRAY ) 
 : ARRAY 
    CREATE ALLOT 
    DOES + @ 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( w -- ) ( VALUE ) 
 : VALUE 
    CONSTANT 
    ; SEE   
 
 \ ( w -- ) ( TO ) 
 : TO 
    TICK 
    STATE @ 
    IF LIT LIT , 
    , 
    LIT ! ! 
    ELSE ! 
    THEN 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- ) ( DEFER ) 
 : DEFER 
    ISNAME 
    LIT ; SEE   , 
    LIT ; SEE   , 
    ; SEE   IMMEDIATE 
 
 \ ( -- ) ( IS ) 
 : IS 
    TICK ! 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( c -- ) ( SKIPK ) skip while equal key 
 : SKIPK 
    BEGIN KEY OVER OVER = 
    IF DROP FALSE ELSE TRUE THEN 
    UNTIL 
    ; SEE   
 
 \ ( c -- ) ( SCANK ) scan while not equal key 
 : SCANK 
    BEGIN KEY OVER OVER = INVERSE 
    IF DROP FALSE ELSE TRUE THEN 
    UNTIL 
    ; SEE   
 
 \ ( -- ) ( ( ) scan while not ') 
 : ( 
    LITERAL ')' SCANK DROP 
    ; SEE   
 
 \ ( -- ) ( \ ) scan to new line 
 : \ 
    LITERAL '\N' SCANK DROP 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 \ two cells stuff 
 
 
 \ ( w1 w2 -- w1 w2 w1 w2 ) ( 2DUP ) 
 : 2DUP 
    OVER OVER 
    ; SEE   
 
 \ ( w1 w2 -- ) ( 2DROP ) 
 : 2DROP 
    DROP DROP 
    ; SEE   
 
 \ ( w1 w2 w3 w4 -- w3 w4 w1 w2 ) ( 2DROP ) 
 : 2SWAP 
    ROT >R ROT R> 
    ; SEE   
 
 \ ( w1 w2 w3 w4 -- w1 w2 w3 w4 w1 w2 ) ( 2OVER ) 
 : 2OVER 
    >R OVER OVER R> 
    SWAP >R SWAP R> 
    ; SEE   
 
 \ ( w1 w2 -- u1 u2 ) ( 2@ ) 
 : 2@ 
    DUP CELL + @ SWAP @ 
    ; SEE   
 
 \ ( w1 w2 w3 w4 -- ) ( 2! ) 
 : 2! 
    SWAP OVER ! CELL + ! 
    ; SEE   
 
 \ ( w1 w2 -- ; SEE   -- w2 w1 ) ( 2>R ) 
 : 2>R 
    SWAP >R >R 
    ; SEE   
 
 \ (  -- w1 w2 ; SEE   w2 w1 -- ) ( 2R> ) 
 : 2R> 
    R> R> SWAP 
    ; SEE   
 
 \ ( -- w1 w2 ; SEE   w2 w1 -- w2 w1 ) ( 2R@ ) 
 : 2R@ 
    R> R> 2DUP >R >R SWAP 
    ; SEE   
 
 \ ( w1 w2 w3 w4 -- w3 w4 ) ( 2NIP ) 
 : 2NIP 
    NIP NIP 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( w -- w/2 ) ( 2/ ) 
 : 2/ 
    1 RSHIFT 
    ; SEE   
 
 \ ( w -- w*2 ) ( 2* ) 
 : 2* 
    1 LSHIFT 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( -- c ) ( BL ) white space to TOS 
 : BL 
    $ 32 
    ; SEE   
 
 \ ( -- c ) ( QU ) double quotes to TOS 
 : QU 
    $ 34 
    ; SEE   
 
 \ ( a -- ) ( ON ) store TRUE at address 
 : ON 
    TRUE SWAP ! 
    ; SEE   
 
 \ ( a -- ) ( OFF ) store FALSE at address 
 : OFF 
    FALSE SWAP ! 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 \ ( a w -- ) ( +! ) plus and store 
 : +! 
    DUP @ + SWAP ! 
    ; SEE   
 
 \ ( w1 w2 w3 -- w4  ( */ ) w4 = w1 * w2 / w3 
 : */ 
    >R BYMUL R> BYMOD DROP 
    ; SEE   
 
 \ ( w1 w2 -- w2 ) ( NIP ) 
 : NIP 
    SWAP DROP 
    ; SEE   
 
 \ ( w1 w2 -- w2 w1 w2 ) ( TUCK ) 
 : TUCK 
    DUP >R SWAP R> 
    ; SEE   
 
 \ ( w -- w | w w  ) ( ?DUP ) 
 : ?DUP 
    DUP IF DUP THEN 
    ; SEE   
 
 : PICK 
 \ ( u -- ) ( PICK ) 
    CELLS SP@ + @ 
    ; SEE   
 
 \ ( u -- ) ( ROLL ) ZZZZ 
 : ROLL 
    DUP 
    BEGIN 
    WHILE SWAP >R 
    REPEAT 
    BEGIN 
    WHILE R> 
    REPEAT 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 \ E.10 The optional Exception set 
 
VARIABLE HANDLER 
 
$ 0 HANDLER ! 
 
 : CATCH 
    SP@ >R 
    HANDLER @ >R 
    EXECUTE 
    R> HANDLER ! 
    R> DROP 
    $ 0 
    ; SEE   
 
 : THROW 
    QDUP IF 
    HANDLER @ >R 
    R> HANDLER ! 
    R> SWAP >R 
    SPTO DROP >R 
    THEN 
    ; SEE   
 
 : ABORT 
    TRUE THROW 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 \ E.12 The optional Facility set 
 
 : +FIELD 
    CREATE OVER , + DOES> @ + 
    ; SEE   
 
 : BEGIN-STRUCTURE 
    CREATE HERE 0 0 , DOES> @ 
    ; SEE   
 
 : END-STRUCTURE 
    SWAP ! 
    ; SEE   
 
 \ --------------------------------------------------------------------- 
 
 BYE 
 
