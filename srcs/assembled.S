/* 
;---------------------------------------------------------------------- 
; Copyright (c) 2026, Alvaro Gomes Sobral Barcellos 
; All rights reserved. 
; 
; Redistribution and use in source and binary forms, with or without 
; modification, are permitted provided that the following conditions 
; are met: 
; 
; 1. Redistributions of source code must retain the above copyright 
;    notice, this list of conditions and the following disclaimer. 
; 
; 2. Redistributions in binary form must reproduce the above copyright 
;    notice, this list of conditions and the following disclaimer in 
;    the documentation and/or other materials provided with the 
;    distribution. 
; 
; THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS 
; "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT 
; LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS 
; FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE 
; COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, 
; INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, 
; BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES, 
; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER 
; CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT 
; LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN 
; ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE 
; POSSIBILITY OF SUCH DAMAGE. 
;--------------------------------------------------------------------- 
*/ 
 
/* 
Copyright 2026 Alvaro Gomes Sobral Barcellos 
 
This program is free software: you can redistribute it and/or modify 
it under the terms of the GNU General Public License as published by 
the Free Software Foundation, either version 2 of the License, or 
(at your option) any later version. 
 
This program is distributed in the hope that it will be useful, 
but WITHOUT ANY WARRANTY; without even the implied warranty of 
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the 
GNU General Public License for more details. 
 
You should have received a copy of the GNU General Public License 
along with this program.  If not, see <http://www.gnu.org/licenses/>. 
*/ 
 
#---------------------------------------------------------------------- 
# AEFORTH2 assembly code for RISCV 
#---------------------------------------------------------------------- 
 
# DJB2 hash for UPPERCASE Forth words inside ( ) 
 
#---------------------------------------------------------------------- 
.section .text
.p2align 2, 0x0

#---------------------------------------------------------------------- 
# macros for inline stacks code

# mask for round-robin stack of 32 * 4 bytes, valid 0 to 31

#.equ stack_deep, (0xFFFFFF7F) 

# using GEMINI round-robin

# generic push into memory
.macro push reg stk
        addi \stk, \stk, -1 * CELL
        sw \reg, 0 (\stk)
.endm

# generic pull from memory
.macro pull reg stk
        lw \reg, 0 (\stk)
        addi \stk, \stk, +1 * CELL
.endm

#---------------------------------------------------------------------- 
# words that update ip 
 
# ( -- ) #; ( EXIT ) 
.equ hash_EXIT, 0x7C7CC745 #; ( EXIT ) 
def_word "exit" hash_EXIT 
        j unnest

# ( -- ) #; ( BRANCH ) 
.equ hash_BRANCH, 0x1E6C4191 #; ( BRANCH ) 
def_word "branch" hash_BRANCH 
branch: 
        lw nos, 0 (ipt) 
        add ipt, ipt, nos 
        j next 
 
# ( w -- ) #; ( ZBRANCH ) equal than zero 
.equ hash_ZBRANCH, 0x7D28616B #; ( ZBRANCH ) 
def_word "zbranch" hash_ZBRANCH 
        mv nos, tos 
        pull tos dsp 
        beq nos, zero, branch 
        addi ipt, ipt, CELL 
        j next 
 
# ( -- w ) #; ( DOCON ), also is LIT 
.equ hash_DOCON, 0x0C67F9AC #; ( DOCON ) 
def_word "docon" hash_DOCON 
        push tos dsp 
        lw tos, 0 (ipt) 
        addi ipt, ipt, CELL 
        j next 
 
# ( -- w ) #; ( DOVAR ) 
.equ hash_DOVAR, 0x0C682A6B #; ( DOVAR ) 
def_word "dovar" hash_DOVAR 
        push tos dsp 
        mv tos, ipt 
        addi ipt, ipt, CELL 
        j next 

#---------------------------------------------------------------------- 
# moves return stack >R R> R@
 
# ( w -- ; -- w ) #; ( >R ) 
.equ hash_TOR, 0x005968A9 #; ( >R )
def_word "tor" hash_TOR 
        push tos rsp 
        pull tos dsp 
        j next 
 
# ( -- w ; w -- ) #; ( R> ) 
.equ hash_RTO, 0x005974E9 #; ( R> )
def_word "rto" hash_RTO 
        push tos dsp 
        pull tos rsp 
        j next 
 
# ( -- w ; w -- w ) #; ( R@ ) 
.equ hash_RAT, 0x00597497 #; ( R@ )
def_word "rat" hash_RAT 
        push tos dsp 
        lw tos, 0 (rsp) 
        j next 
 
#---------------------------------------------------------------------- 
# moves stack pointers RP@ RP! SP@ SP!

# ( -- rsp ) #; ( RP@ ) 
.equ hash_RPAT, 0x0B880527 #; ( RP@ )
def_word "rpat" hash_RPAT 
        push tos dsp 
        mv tos, rsp 
        j next 
 
# ( -- dsp ) #; ( SP@ ) 
.equ hash_SPAT, 0x0B8811E6 #; ( SP@ )
def_word "spat" hash_SPAT 
        push tos dsp 
        mv tos, dsp 
        j next 
 
# ( rsp -- ) #; ( RP! ) 
.equ hash_rspO, 0x0B880546 #; ( RP! )
def_word "rspo" hash_rspO 
        mv rsp, tos 
        pull tos dsp 
        j next 
 
# ( dsp -- ) #; ( SP! ) 
.equ hash_dspO, 0x0B881187 #; ( SP! )
def_word "dspo" hash_dspO 
        mv dsp, tos 
        pull tos dsp 
        j next 
 
#---------------------------------------------------------------------- 
# moves data stack 
 
# ( w -- ) #; ( DROP ) 
.equ hash_DROP, 0x7C7F5C2C #; ( DROP ) 
def_word "drop" hash_DROP 
        pull tos dsp 
        j next 
 
# ( w -- w w ) #; ( DUP ) 
.equ hash_DUP, 0x0B87BC84 #; ( DUP ) 
def_word "dup" hash_DUP 
        push tos dsp 
        j next 
 
# ( w1 w2 -- w1 w2 w1 ) #; ( OVER ) 
.equ hash_OVER, 0x7C84398B #; ( OVER ) 
def_word "over" hash_OVER 
        push tos dsp 
        lw tos, CELL (dsp) 
        j next 
 
# ( w1 w2  -- w2 w1 ) #; ( SWAP ) 
.equ hash_SWAP, 0x7C8A3910 #; ( SWAP ) 
def_word "swap" hash_SWAP 
        lw nos, 0 (dsp) 
        sw tos, 0 (dsp) 
        mv tos, nos 
        j next 
 
# ( w1 w2 W3 -- w3 w1 w2 ) #; ( ROT ) 
.equ hash_ROT, 0x0B8807CC #; ( ROT ) 
def_word "rot" hash_ROT 
        lw nos, 0 (dsp) 
        lw trd, CELL (dsp) 
        sw trd, 0 (dsp) 
        sw tos, CELL (dsp) 
        mv tos, nos 
        j next 
 
#---------------------------------------------------------------------- 
# access memory 

# ( a -- w ) #; ( @ ) 
.equ hash_FETCH, 0x0002B5E5 #; ( @ )
def_word "fetch" hash_FETCH 
        lw tos, 0 (tos) 
        j next 
 
# ( w a -- ) #; ( ! ) 
.equ hash_STORE, 0x0002B584 #; ( ! )
def_word "store" hash_STORE 
        pull nos dsp 
        sw nos, 0 (tos) 
        pull tos dsp 
        j next 
 
# ( a -- c ) #; ( C@ ) 
.equ hash_CFETCH, 0x005972E6 #; ( C@ )
def_word "cfetch" hash_CFETCH 
        lb tos, 0 (tos) 
        j next 

# ( c a -- ) #; ( C! ) 
.equ hash_CSTORE, 0x00597287 #; ( C! )
def_word "cstore" hash_CSTORE 
        pull nos dsp 
        sb nos, 0 (tos) 
        pull tos dsp 
        j next 
 
#---------------------------------------------------------------------- 
# arithmetic 
 
# ( w1 -- w2 ) #; ( ABS ) w2 = |w1|
.equ hash_ABS, 0x0B87B6B5 #; ( ABS )
def_word "ABS" hash_ABS
        bge zero, tos, 100f
        li nos, -1
        xor tos, tos, nos
        addi tos, tos, 1 
100:
        j next 
 
# ( w1 w2 -- w3 ) #; ( - ) addition w1 + w2
.equ hash_PLUS, 0x0002B58E #; ( + )
def_word "plus" hash_PLUS
        pull nos dsp 
        add tos, nos, tos 
        j next 
 
# ( w1 w2 -- w3 ) #; ( - ) subtract w1 - w2
.equ hash_MINUS, 0x0002B588 #; ( - ) 
def_word "minus" hash_MINUS 
        pull nos dsp 
        sub tos, nos, tos 
        j next 
 
# ( w1 w2 -- w3 w4 ) multiply w1 * w2, double result 
.equ hash_BYMUL, 0x005972C2 #; ( M* ) 
def_word "bymul", hash_BYMUL 
        pull trd dsp 
        mul nos, trd, tos 
        mulh tos, trd, tos
        push nos dsp 
        j next 
 
# ( w1 w2 -- w3 w4 ) divide w1 / w2, reminder and quontient 
.equ hash_BYMOD, 0x7C4D1C6C #; ( /MOD ) 
def_word "bymod", hash_BYMOD 
        beqz tos, by_zero 
        pull trd dsp 
        rem nos, trd, tos 
        div tos, trd, tos 
        push nos dsp 
        j next 
 
#---------------------------------------------------------------------- 
# logics 

# ( w1 w2 -- w3 ) #; ( AND ) w1 AND w2 
.equ hash_AND, 0x0B87B72E #; ( AND ) 
def_word "and" hash_AND 
        pull nos dsp 
        and tos, nos, tos 
        j next 
 
# ( w1 w2 -- w3 ) #; ( OR ) w1 OR w2
.equ hash_OR, 0x00597378 #; ( OR )
def_word "or" hash_OR 
        pull nos dsp 
        or tos, nos, tos 
        j next 
 
# ( w1 w2 -- w3 ) #; ( XOR ) w1 XOR w2
.equ hash_XOR, 0x0B883040 #; ( XOR ) 
def_word "xor" hash_XOR 
        pull nos dsp 
        xor tos, nos, tos 
        j next 
 
# ( w1 -- w2 ) #; ( INVERSE) w1
.equ hash_INVERSE, 0x2D6AA2B5 #; ( INVERSE ) 
def_word "inverse", hash_INVERSE 
        # xori fst, fst, -1 
        not tos, tos 
        j next 
 
# ( w1 -- w2 ) #; ( NEGATE ), arithmetic inverse 
.equ hash_NEGATE, 0x26B37A79 #; ( NEGATE ) 
def_word "negate", hash_NEGATE 
        # sub fst, zero, fst 
        neg tos, tos 
        j next 
 
# ( w1 w2 -- w1<<w2 ) #; ( LSHIFT ) w1 << W2 shift left some bits 
.equ hash_LSHIFT, 0x2C5784C9 #; ( LSHIFT ) 
def_word "lshift", hash_LSHIFT 
        pull nos dsp 
        sll tos, nos, tos 
        j next 
 
# ( w1 w2 -- w1>>w2 ) #; ( RSHIFT ) w1 >> w2 shift right some bits 
.equ hash_RSHIFT, 0x416E6B97 #; ( RSHIFT ) 
def_word "rshift", hash_RSHIFT 
        pull nos dsp 
        srl tos, nos, tos 
        j next 

#--------------------------------------------------------------------- 

# comparation 

# ( w1 w2 -- T|F ) #; ( = ) 
.equ hash_EQU, 0x0002B598  #; ( = ) 
def_word "equ" hash_EQU 
        pull nos dsp 
        beq tos, nos, istrue 
        j isfalse 
 
# ( w1 w2 -- T|F ) #; ( < ) w1 < w2 
.equ hash_LESS, 0x0002B599 #; ( < ) 
def_word "less" hash_LESS 
        pull nos dsp 
        blt nos, tos, istrue 
        j isfalse 
 
# ( u1 u2 -- T|F ) #; ( U< ) u1 < u2 
.equ hash_ULESS, 0x005973CC #; (U< ) 
def_word "uless" hash_ULESS 
        pull nos dsp 
        bltu nos, tos, istrue 
        j isfalse 

#--------------------------------------------------------------------- 

# implementation dependent stuff 

#--------------------------------------------------------------------- 
# constants 
 
# ( -- 0xFFFFFFFF ) #; ( TRUE ) 
.equ hash_TRUE, 0x7C879BF3 #; ( TRUE ) 
def_word "true" hash_TRUE 
        push tos dsp 
istrue: 
        addi tos, zero, TRUE 
        j next 
 
# ( -- 0x00000000 ) #; ( FALSE ) 
.equ hash_FALSE, 0x0C3C6778 #; ( FALSE ) 
def_word "false" hash_FALSE 
        push tos dsp 
isfalse: 
        addi tos, zero, FALSE         
        j next 
 
# ( -- 0x80000000 ) #; ( NAN ) #; return error and flag IMMEDIATE 
.equ hash_NAN, 0x0B87D404 #; ( NAN ) 
def_word "nan" hash_NAN 
# all errors 
by_error:         # return error
by_over:         # stack overflow
by_under:         # stack underflow
by_zero:         # division by zero
        push tos dsp 
        lui tos, %hi(FLAG_IMM)
        j next 
 
# ( -- 1 ) #; ( CHAR ) #; ASCII sizeof a CHAR, usualy 8 bits 
.equ hash_CHAR, 0x7C81EE9D #; ( CHAR ) 
def_word "char" hash_CHAR
        push tos dsp 
        li tos, 1
        j next 
 
# ( w -- w ) #; ( CHARS ) #; sized to CHAR 
.equ hash_CHARS, 0x0CBFC26E #; ( CHARS ) 
def_word "chars" hash_CHARS
        # slli tos, tos, 0
        j next 
 
# ( -- 4 ) #; ( CELL ) #; sizeof a CELL, usualy 32 bits 
.equ hash_CELL, 0x7C81B0A3 #; ( CELL ) 
def_word "cell" hash_CELL 
        push tos dsp 
        li tos, 4 
        j next 
 
# ( u -- u*4 ) #; ( CELLS ) #; sized to CELL
.equ hash_CELLS, 0x0CB7C550 #; ( CELLS )
def_word "cells" hash_CELLS
        slli tos, tos, 2 
        j next 
 
# -------------------------------------------------------------------- 
# variables 
 
# ( w -- usr[w] )  ( USER ) start of user array 
.equ hash_USER, 0x7C84F154 #; ( USER )
def_word "user" hash_USER 
        push tos dsp
        mv tos, usr
        j next

# the first cell (0) at user array is reserved
 
# ( -- sp0 )  ( SP0 ) base of data stack 
.equ hash_SP0, 0x0B881196 #; ( SP0 )
def_word "sp0" hash_SP0 
        push tos dsp
        mv tos, usr
        addi tos, tos, SPTR * CELL
        j next
 
# ( -- rp0 )  ( RP0 ) base of data stack 
.equ hash_RP0, 0x0B880557 #; ( RP0 )
def_word "rp0" hash_RP0 
        push tos dsp
        mv tos, usr
        addi tos, tos, RPTR * CELL
        j next
 
# ( -- pike )  ( PIKE ) last DP before compile 
.equ hash_PIKE, 0x7C8A12B2 #; ( PIKE )
def_word "pike" hash_PIKE 
        push tos dsp
        mv tos, usr
        addi tos, tos, PIKE * CELL
        j next
 
# ( -- latest )  ( LATEST ) last word in linked list 
.equ hash_LATEST, 0x2ADAAFBE #; ( LATEST )
def_word "latest" hash_LATEST 
        push tos dsp
        mv tos, usr
        addi tos, tos, LAST * CELL
        j next
 
# ( -- heap )  ( DP ) next free cellin heap
.equ hash_DP, 0x00597251 #; ( DP )
def_word "heap" hash_DP
        push tos dsp
        mv tos, usr
        addi tos, tos, HEAP * CELL
        j next
 
# ( -- state )  ( STATE ) indicate the state of forth 
.equ hash_STATE, 0x0DD1F032 #; ( STATE )
def_word "state" hash_STATE 
        push tos dsp
        mv tos, usr
        addi tos, tos, STAT * CELL
        j next
 
# ( -- base )  ( BASE ) indicate the radix for numbers 
.equ hash_BASE, 0x7C8025F0 #; ( BASE )
def_word "base" hash_BASE 
        push tos dsp
        mv tos, usr
        addi tos, tos, HEAP * CELL
        j next
 
#---------------------------------------------------------------------
# minimal system ecalls 

# ( return -- ) #; ( BYE )
.equ hash_BYE, 0x0B87C61B #; ( BYE ) 
def_word "bye" hash_BYE
        call _exit
        j next

# ( -- c ) #; ( KEY )
.equ hash_KEY, 0x0B87F112 #; ( KEY ) 
def_word "key" hash_KEY
        push tos dsp
        call _getc
        j next

# ( c -- ) #; ( EMIT )
.equ hash_EMIT, 0x7C7C87D0 #; ( EMIT ) 
def_word "emit" hash_EMIT
        call _putc
        pull tos dsp
        j next

# ( -- w ) #; ( TIMES ) return clock ticks
.equ hash_TIMES, 0x0D841FA3 #; ( TIMES )
def_word "times" hash_TIMES
        push tos dsp
        call _tick
        j next

#--------------------------------------------------------------------- 

# from milliforth-sector

#----------------------------------------------------------------------

# ( 0 -- FALSE | TRUE), not zero at top ?
.equ hash_NILQ, 0x00596816 #; ( 0# )
def_word "nilq", hash_NILQ
        beqz tos, isfalse
        j istrue

# ( w1 w2 -- w), NOT(w1 AND w2)
.equ hash_NAND, 0x7C8254C0 #; ( NAND )
def_word "nand" hash_NAND
        pull nos dsp 
        and tos, tos, nos
        not tos, tos
        j next

# ( -- usr ) #; ( U@ ) pointer to user array 
.equ hash_UAT, 0x005973B0 #; ( U@ )
def_word "douse" hash_UAT 
        push tos dsp 
        mv tos, usr 
        j next 

# ( -- ) #; ( : ) colon for hash and seek
.equ hash_COLON, 0x0002B59F #; ( : )
def_word "colon" hash_COLON

        push tos dsp

# save here, panic if semis not follow elsewhere
        lw nos, HEAP * CELL (usr)
        sw nos, PIKE * CELL (usr)

# stat is 'compile' == 1
        li nos, COMPILE
        sw nos, STAT * CELL (usr)

# make a header

header:

# copy last into (here)
        lw tos, LAST * CELL (usr)
        call comma

# get a hash of the next token
        call hash

# copy hash into (here)
docomma:
        call comma

        pull tos dsp

        j next

# ( -- ) #; ( ; ) semis for hash and seek
.equ hash_SEMIS, 0x0002B59E #; ( ; )
def_word "semis" hash_SEMIS IMMEDIATE

        push tos dsp

# update last, panic if colon not lead elsewhere
        lw nos, PIKE * CELL (usr)
        sw nos, LAST * CELL (usr)

# stat is 'execute' == 0

        li nos, EXECUTE
        sw nos, STAT * CELL (usr)

# compound words must ends with exit

        la tos, xt_exit

        j docomma

# DUP 0 SWAP LESS ? 
# ( w -- ) #; ( GBRANCH ) greater than zero 
.equ hash_GBRANCH, 0x689E2DB6 #; ( GBRANCH ) 
def_word "gbranch" hash_GBRANCH 
        mv nos, tos 
        pull tos dsp 
        blt zero, nos, branch 
        addi ipt, ipt, CELL 
        j next 
 
# ( -- ) #; ( ', ) I call donut, but is postpone 
.equ hash_DONUT, 0x005965EE #; ( ', )
def_word "donut" hash_DONUT
        push tos dsp
        call hash
        call seek
	# An ambiguous condition exists if name is not found
        beqz tos, miss
        call comma
        pull tos dsp
        j next 

# skip till end-of-line (\n)
# must be IMMEDIATE or breaks compilation 
.equ hash_BACKSLASH, 0x0002B5F9 #; ( \ )
# ( --  ) #; ( \ ) 
def_word "backslash" hash_BACKSLASH IMMEDIATE
        push tos dsp
        li fty, 0x0A 
100:
        call _getc
        bne tos, fty, 100b
        pull tos dsp
        j next

# load a hexadecimal to a value
.equ hash_dollar, 0x0002B581 #; ( $ )
# (  -- w ) #; ( $ ) 
def_word "dollar" hash_dollar IMMEDIATE
        push tos dsp
        call hexto
        j next

# show a value in hexadecimal
# ( w -- ) #; ( . ) 
.equ hash_DOT, 0x0002B58B #; ( . )
def_word "dot" hash_DOT
        call tohex
        pull tos dsp
        j next

# see last word
# ( -- ) #; ( SEE ) 
.equ hash_SEE, 0x0B881316 #; ( SEE )
def_word "see" hash_SEE
        push tos dsp

        lw fth, LAST * CELL (usr)
        lw fty, HEAP * CELL (usr)
        
        call dump
        
        pull tos dsp
        
        j next
        
# see data stack
# ( -- ) #; ( .S )
.equ hash_DOTS, 0x005966B8 #; ( .S )
def_word "dots" hash_DOTS
        push tos dsp
        
        li tos, 'S'
        call _putc

        mv fth, dsp
        lw fty, SPTR * CELL (usr)

        call view

        pull tos dsp
        j next

# see return stack
# ( -- ) #; ( .R )
.equ hash_DOTR, 0x005966B9 #; ( .R ) 
def_word "dotr" hash_DOTR
        push tos dsp
        
        li tos, 'R'
        call _putc

        mv fth, rsp
        lw fty, RPTR * CELL (usr)

        call view

        pull tos dsp
        j next

# see pointers
# ( -- ) #; ( .R )
.equ hash_SRI, 0x0B88112D #; ( SRI )
def_word "sri" hash_SRI
        push tos dsp
        call show
	pull tos dsp
	j next
 
#----------------------------------------------------------------------
# print a stack in line, top to bottom
view:
        spush ra

        mv tos, fth
        call tohex
        
        li tos, ' '
        call _putc

        li tos, '['
        call _putc
100:        
        lw tos, 0 (fth)
        call tohex
        
        li tos, ' '
        call _putc

        addi fth, fth, CELL

        blt fth, fty, 100b
        
        li tos, ']'
        call _putc

        li tos, ' '
        call _putc

        mv tos, fty
        call tohex

        spull ra
        ret

#----------------------------------------------------------------------
hexto:
# safe inside Forth words, direct use getc
# strict to use a0, a1, a2, a7 in getc 
# using a3 a6 a7 as extras for easy

        # saves

        spush ra

        spush fty

        spush fth

        # prepare space
        li fty, BL

        # clear result
        mv fth, zero

        # skip spaces
100:
        call _getc

        # controls ?
        ble tos, fty, 100b

        # verify ASCII valid digit and convert it
200:

        # valid digit, 0-9 and A-F
        addi tos, tos, -48

        blt tos, zero, 700f

        # 0-9 ?
        li nos, 10

        blt tos, nos, 300f

        # lower to upper
        andi tos, tos, 0xDF

        # normalize gap ascii 9 to A
        addi tos, tos, -7

300:
        # verify radix
        li nos, 15

        bgt tos, nos, 700f

        # multiply by base :) 

        slli fth, fth, 4

        # add the value :)

        or fth, fth, tos

        # scan spaces
400:
        call _getc

        # controls ?
        blt tos, fty, 400b

        # more than space ?
        blt fty, tos, 200b

        # copy value 
500:
        mv tos, fth

        # loads

        spull fth

        spull fty

        spull ra

        ret

        # return NaN when error
700:
        lui trd, %hi(FLAG_IMM)

        beqz zero, 500b

#---------------------------------------------------------------------
# number>        ( only hexadecimal )
# input: tos        ( w -- ) 
# output: display hexadecimal value
# 
tohex:

        # saves

        spush ra

        spush fty

        spush fth

        # prepare

        mv fty, tos

        li fth, CELL * 8

        # rolls
100:
        blez fth, 300f

        addi fth, fth, -4

        srl tos, fty, fth

        andi tos, tos, 15

# mask
        li nos, 10

        blt tos, nos, 200f

        addi tos, tos, 7

200:
        addi tos, tos, 48

        call _putc

        j 100b
300:
        # loads

        spull fth

        spull fty

        spull ra

        ret


#--------------------------------------------------------------------- 
# show the pointers dsp, rsp, ipt and 4 cells contents
show:
        # saves
        spush ra

	putch '\n'
	
	putch 'S'
	putch ' '
	mv tos, dsp
	call tohex
	putch ' '
	
	mv tos, dsp
	call four
	putch '\n'

	putch 'R'
	putch ' '
	mv tos, rsp
	call tohex
	putch ' '

	mv tos, rsp
	call four
	putch '\n'

	putch 'I'
	putch ' '
	mv tos, ipt
	call tohex
	putch ' '

	mv tos, ipt
	call four
	putch '\n'

        # loads
        spull ra

	ret

#--------------------------------------------------------------------- 
four:
        # saves
        spush ra

	mv fty, tos
	
	putch '['

	lw tos, 0 (fty)
	call tohex
	putch '|'

	lw tos, 4 (fty)
	call tohex
	putch '|'

	lw tos, 8 (fty)
	call tohex
	putch '|'

	lw tos, 12 (fty)
	call tohex

	putch ']'

	# loads
	spull ra

	ret
	
#--------------------------------------------------------------------- 
# dumps memory content from fth to nth
# 
dump:
        # saves
        spush ra

/*

        li tos, '\n'
        call _putc

        li tos, '['
        call _putc
        
        mv tos, fth
        call tohex

        li tos, '~'
        call _putc

        mv tos, nth
        call tohex

        li tos, ']'
        call _putc
        
*/

        li tos, '\n'
        call _putc

100:
        ble fty, fth, 200f

        li tos, ' '
        call _putc
        
        mv tos, fth
        call tohex

        li tos, ':'
        call _putc

        lw tos, 0 (fth)
        call tohex

        li tos, ' '
        call _putc

        li tos, '\n'
        call _putc

        addi fth, fth, CELL

        j 100b 

200:
        # loads
        spull ra

        ret
        

#--------------------------------------------------------------------- 
# 13/11/2026, 
#        used call it PERFOM but discover that 
#        GForth 0.2 define : PERFORM @ EXECUTE ; 
#        then change it to BEHAVE
# 
# ( w -- ) #; #; ( BEHAVE ), does a native jump 
# to return at j next, at end do: ' jalr zero, 0 (ra) ' 
# must preserve ra ipt dsp rsp tos usr nib 
.equ hash_BEHAVE, 0x1CD31C18 #; ( BEHAVE )
def_word "behave", hash_BEHAVE
        mv nos, tos 
        pull tos dsp 
        jalr ra, 0 (nos) 
        j next 

/* 

# Using BEHAVE, beware of call it with proper setup

entry_point:
# at init of function, preserve those, use 32 for align
        addi sp, sp, -32
        sw ipt, 0(sp)
        sw dsp, 4(sp)
        sw rsp, 8(sp)
        sw tos, 12(sp)
        sw usr, 16(sp)
        sw nib, 20(sp)
        sw ra,  24(sp)

        ~~~~~~~~~~~~~~~~~~~
        ~~DO_WHAT_IS_NEED~~
        ~~~~~~~~~~~~~~~~~~~

# at quit of function, restore those, use 32 for align
        lw ipt, 0(sp)
        lw dsp, 4(sp)
        lw rsp, 8(sp)
        lw tos, 12(sp)
        lw usr, 16(sp)
        lw nib, 20(sp)
        lw ra,  24(sp)
        addi sp, sp, 32

# return
        jalr zero, 0 (ra)

*/

#--------------------------------------------------------------------- 
# counts forth heart beatsi on MITC
# t0 counts next executed, t1 counts primitives, t2 counts compiled
#
.ifdef beats

.equ hash_TOBEATS, 0x6BC0B39A #; ( >BEATS )
.equ hash_BEATSTO, 0x1CCFA27A #; ( BEATS> )
.equ hash_ZBEATS,  0x554440FE #; ( ZBEATS )

# ( t2 t1 t0 -- ) #; ( >BEATS ) 
def_word "tobeats" hash_TOBEATS 
        mv cn0, tos
        pull cn1 dsp
        pull cn2 dsp
        pull tos dsp
        j next

# ( -- t2 t1 t0 ) #; ( BEATS> ) 
def_word "beatsto" hash_BEATSTO 
        push tos dsp
        push cn2 dsp
        push cn1 dsp
        mv tos, cn0
        j next

# ( -- ) #; ( 0BEATS ) 
def_word "zbeats" hash_ZBEATS
        mv cn0, zero
        mv cn1, zero
        mv cn2, zero
        j next

.endif

#---------------------------------------------------------------------

