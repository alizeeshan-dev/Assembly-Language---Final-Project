TITLE Typing Speed Tester

INCLUDE Irvine32.inc

BUFFER_SIZE     = 500
NAME_SIZE       = 32
RECORD_SIZE     = 64
MAX_RECORDS     = 100

GENERIC_WRITE         = 40000000h
GENERIC_READ          = 80000000h
FILE_SHARE_READ       = 00000001h
OPEN_ALWAYS           = 4
CREATE_ALWAYS         = 2
FILE_ATTRIBUTE_NORMAL = 80h
FILE_END              = 2
INVALID_HANDLE_VALUE  = -1

.data
    filename        BYTE "leaderboard.dat", 0
    
    strHeader       BYTE "=============================================", 0Dh, 0Ah
                    BYTE "      TYPING SPEED TESTER                    ", 0Dh, 0Ah
                    BYTE "=============================================", 0
    strMenu         BYTE 0Dh, 0Ah, "1. Start New Test", 0Dh, 0Ah
                    BYTE "2. View Leaderboards", 0Dh, 0Ah
                    BYTE "3. Change Theme", 0Dh, 0Ah
                    BYTE "4. Exit", 0Dh, 0Ah
                    BYTE "5. Clear Leaderboard File", 0Dh, 0Ah
                    BYTE "Select Option: ", 0
    strThemes       BYTE 0Dh, 0Ah, "--- THEMES ---", 0Dh, 0Ah
                    BYTE "1. Classic (Gray)", 0Dh, 0Ah
                    BYTE "2.  Hacker (Green)", 0Dh, 0Ah
                    BYTE "3. Ocean (Cyan)", 0Dh, 0Ah
                    BYTE "4. Alert (Red)", 0Dh, 0Ah
                    BYTE "Select Color: ", 0

    strDiffPrompt   BYTE 0Dh,0Ah,"Select Difficulty:",0Dh,0Ah
                    BYTE "1. Easy",0Dh,0Ah
                    BYTE "2.  Medium",0Dh,0Ah
                    BYTE "3. Hard",0Dh,0Ah
                    BYTE "Choice: ",0

    strAskName      BYTE "Enter Name: ", 0
    strStart        BYTE 0Dh, 0Ah, "Type the sentences below precisely.  Press ENTER when done.", 0Dh, 0Ah, 0
    strResults      BYTE 0Dh, 0Ah, "--- RESULTS ---", 0Dh, 0Ah, 0
    strSpeed        BYTE "Speed (WPM): ", 0
    strAccLabel     BYTE "Accuracy (%): ", 0
    strSaved        BYTE "Score saved.", 0Dh, 0Ah, 0
    strWait         BYTE 0Dh, 0Ah, "Press any key.. .", 0
    strNoData       BYTE "No valid records found.", 0
    strCleared      BYTE 0Dh, 0Ah, "Leaderboard file cleared.", 0Dh, 0Ah, 0

    strEasyHeader   BYTE 0Dh,0Ah,"=== EASY LEADERBOARD ===",0Dh,0Ah,0
    strMedHeader    BYTE 0Dh,0Ah,"=== MEDIUM LEADERBOARD ===",0Dh,0Ah,0
    strHardHeader   BYTE 0Dh,0Ah,"=== HARD LEADERBOARD ===",0Dh,0Ah,0
    strRankHeader   BYTE "RANK  NAME                      WPM   ACC", 0Dh, 0Ah
                    BYTE "---------------------------------------------", 0Dh, 0Ah, 0
    
    textE1 BYTE "the cat sits on the warm mat near the window",0
    textE2 BYTE "i like to read books and listen to soft music",0
    textE3 BYTE "we walk to school together every single morning",0

    textM1 BYTE "The quick brown fox jumps over the lazy dog every evening.",0
    textM2 BYTE "Computer organization shows how memory, CPU and devices work together.",0
    textM3 BYTE "Practice typing daily to improve both your speed and accuracy steadily.",0

    textH1 BYTE "Programming in assembly language requires precision, patience, and a clear understanding of low level CPU behavior.",0
    textH2 BYTE "Typing long sentences with mixed vocabulary, subtle phrasing, and frequent shifts in rhythm seriously challenges concentration.",0
    textH3 BYTE "Under exam pressure, maintaining accuracy while sustaining a high typing speed becomes a demanding but rewarding mental exercise.",0

    easyArray   DWORD OFFSET textE1, OFFSET textE2, OFFSET textE3
    medArray    DWORD OFFSET textM1, OFFSET textM2, OFFSET textM3
    hardArray   DWORD OFFSET textH1, OFFSET textH2, OFFSET textH3

    numEasy     DWORD 3
    numMed      DWORD 3
    numHard     DWORD 3

    currentColor    DWORD 7
    userName        BYTE NAME_SIZE DUP(0)
    inputBuffer     BYTE BUFFER_SIZE DUP(0)
    targetString    DWORD ? 
    
    startTime       DWORD ?
    endTime         DWORD ?
    totalTime       DWORD ?
    finalWPM        DWORD ?
    finalAcc        DWORD ?
    lenTarget       DWORD ?
    typedLen        DWORD ?
    mistakes        DWORD ?
    currentDiff     DWORD ?
    
    fHandle         HANDLE ?
    bytesRead       DWORD ? 
    bytesWritten    DWORD ?
    
    recBuffer       BYTE RECORD_SIZE DUP(0)

    rawBuffer       BYTE MAX_RECORDS * RECORD_SIZE DUP(0)
    sortBufferEasy  BYTE MAX_RECORDS * RECORD_SIZE DUP(0)
    sortBufferMed   BYTE MAX_RECORDS * RECORD_SIZE DUP(0)
    sortBufferHard  BYTE MAX_RECORDS * RECORD_SIZE DUP(0)
    countEasy       DWORD 0
    countMed        DWORD 0
    countHard       DWORD 0

    lastIndex       DWORD -1


.code

BubbleSortGeneric PROTO STDCALL pCount:DWORD, pBuf:DWORD
PrintLeaderboardGeneric PROTO STDCALL
ApplyTheme PROTO STDCALL

main PROC
    call Randomize

menu_loop:
    call ApplyTheme
    call Clrscr
    
    mov edx, OFFSET strHeader
    call WriteString
    
    mov edx, OFFSET strMenu
    call WriteString
    
    call ReadDec
    
    cmp eax, 1
    je  option_test
    cmp eax, 2
    je  option_view
    cmp eax, 3
    je  option_theme
    cmp eax, 4
    je  option_exit
    cmp eax, 5
    je  option_clear
    jmp menu_loop

option_test:
    call StartTest
    jmp menu_loop

option_view:
    call ViewScores
    jmp menu_loop

option_theme:
    call SelectTheme
    jmp menu_loop

option_clear:
    call ClearLeaderboard
    jmp menu_loop

option_exit:
    exit
main ENDP

StartTest PROC
    call Clrscr
    
    mov edx, OFFSET strAskName
    call WriteString
    mov edx, OFFSET userName
    mov ecx, NAME_SIZE
    call ReadString

select_diff:
    call Clrscr
    mov edx, OFFSET strDiffPrompt
    call WriteString
    call ReadDec
    cmp eax,1
    je diff_ok
    cmp eax,2
    je diff_ok
    cmp eax,3
    je diff_ok
    jmp select_diff

diff_ok:
    mov currentDiff,eax

    mov ebx,currentDiff
    cmp ebx,1
    je use_easy_count
    cmp ebx,2
    je use_med_count
    jmp use_hard_count

use_easy_count:
    mov eax,numEasy
    jmp do_random_pick
use_med_count:
    mov eax,numMed
    jmp do_random_pick
use_hard_count:
    mov eax,numHard

do_random_pick:
    cmp eax,1
    jle single_sentence

choose_sentence:
    push eax
    call RandomRange
    mov ecx,eax
    mov eax,lastIndex
    cmp eax,-1
    je chosen_ok
    cmp ecx,eax
    jne chosen_ok
    pop eax
    jmp choose_sentence
chosen_ok:
    mov eax,ecx
    pop ecx
    jmp index_ready

single_sentence:
    mov eax,0

index_ready:
    mov lastIndex,eax
    shl eax,2

    mov ebx,currentDiff
    cmp ebx,1
    je pick_easy
    cmp ebx,2
    je pick_med
    jmp pick_hard

pick_easy:
    mov ebx,OFFSET easyArray
    add ebx,eax
    mov eax,[ebx]
    jmp set_target

pick_med:
    mov ebx,OFFSET medArray
    add ebx,eax
    mov eax,[ebx]
    jmp set_target

pick_hard:
    mov ebx,OFFSET hardArray
    add ebx,eax
    mov eax,[ebx]

set_target:
    mov targetString,eax
    
    mov edx, OFFSET strStart
    call WriteString
    
    mov eax, 14
    call SetTextColor
    mov edx, targetString
    call WriteString
    call Crlf
    call ApplyTheme
    
    call GetMseconds
    mov startTime, eax
    
    mov edx, OFFSET inputBuffer
    mov ecx, BUFFER_SIZE
    call ReadString
    
    call GetMseconds
    mov endTime, eax
    
    mov eax, endTime
    sub eax, startTime
    mov totalTime, eax
    
    call Calculate
    
    mov edx, OFFSET strResults
    call WriteString
    
    mov edx, OFFSET strSpeed
    call WriteString
    mov eax, finalWPM
    call WriteDec
    call Crlf
    
    mov edx, OFFSET strAccLabel
    call WriteString
    mov eax, finalAcc
    call WriteDec
    mov al, '%'
    call WriteChar
    call Crlf
    
    call SaveToFile
    
    mov edx, OFFSET strSaved
    call WriteString
    
    mov edx, OFFSET strWait
    call WriteString
    call ReadChar
    ret
StartTest ENDP

Calculate PROC
    push esi
    push edi
    push ebx
    push edx
    
    mov edx, targetString
    call StrLength
    mov lenTarget, eax
    
    mov edx, OFFSET inputBuffer
    call StrLength
    mov typedLen, eax
    
    mov eax,lenTarget
    mov ebx,typedLen
    cmp eax,ebx
    jle use_eax_min
    mov ecx,ebx
    jmp minmax_set
use_eax_min:
    mov ecx,eax
minmax_set:
    mov mistakes,0

    mov esi, OFFSET inputBuffer
    mov edi, targetString

cmp_loop:
    cmp ecx,0
    je cmp_done
    mov al,[esi]
    mov bl,[edi]
    cmp al,bl
    je chars_ok
    mov eax,mistakes
    inc eax
    mov mistakes,eax
chars_ok:
    inc esi
    inc edi
    dec ecx
    jmp cmp_loop

cmp_done:
    mov eax,lenTarget
    mov ebx,typedLen
    cmp eax,ebx
    jg target_longer
    sub ebx,eax
    jmp have_extra
target_longer:
    sub eax,ebx
    mov ebx,eax
have_extra:
    cmp ebx,0
    je no_extra
    mov eax,mistakes
    add eax,ebx
    mov mistakes,eax
no_extra:

    mov eax,lenTarget
    mov ebx,typedLen
    cmp eax,ebx
    jge use_eax_max
    mov edx,ebx
    jmp have_max
use_eax_max:
    mov edx,eax
have_max:
    cmp edx,0
    je zero_acc
    mov eax,edx
    mov ebx,mistakes
    cmp ebx,eax
    jle ok_m
    mov ebx,eax
ok_m:
    sub eax,ebx
    cmp eax,0
    jge acc_nonneg
    mov eax,0
acc_nonneg:
    imul eax,100
    mov ebx,edx
    xor edx,edx
    div ebx
    mov finalAcc,eax
    jmp speed_calc

zero_acc:
    mov finalAcc,0

speed_calc:
    mov eax,typedLen
    cmp eax,0
    je zero_wpm
    
    mov ebx,12000
    mul ebx
    
    mov ebx,totalTime
    cmp ebx,0
    je fast_wpm
    
    xor edx,edx
    div ebx
    mov finalWPM,eax
    jmp done_calc

fast_wpm:
    mov finalWPM,999
    jmp done_calc

zero_wpm:
    mov finalWPM,0

done_calc:
    pop edx
    pop ebx
    pop edi
    pop esi
    ret
Calculate ENDP

SaveToFile PROC
    push esi
    push edi
    push ebx
    push ecx
    push edx
    
    mov edi, OFFSET recBuffer
    mov ecx, RECORD_SIZE
    mov al, 0
    rep stosb
    
    mov edx, OFFSET userName
    call StrLength
    mov ecx, eax
    cmp ecx, 31
    jle name_ok
    mov ecx, 31
name_ok:
    mov esi, OFFSET userName
    mov edi, OFFSET recBuffer
    rep movsb
    
    mov eax, finalWPM
    mov DWORD PTR [recBuffer + 32], eax
    
    mov eax, finalAcc
    mov DWORD PTR [recBuffer + 36], eax

    mov eax,currentDiff
    mov DWORD PTR [recBuffer + 40],eax
    
    INVOKE CreateFile, 
           ADDR filename, GENERIC_WRITE, FILE_SHARE_READ, NULL,
           OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0
           
    mov fHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je  save_done
    
    INVOKE SetFilePointer, fHandle, 0, 0, FILE_END
    
    INVOKE WriteFile, fHandle, ADDR recBuffer, RECORD_SIZE, ADDR bytesWritten, 0
    
    INVOKE CloseHandle, fHandle
    
save_done:
    pop edx
    pop ecx
    pop ebx
    pop edi
    pop esi
    ret
SaveToFile ENDP

ClearLeaderboard PROC
    INVOKE CreateFile,
           ADDR filename, GENERIC_WRITE, FILE_SHARE_READ, NULL,
           CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0
    mov fHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je  clear_done
    INVOKE CloseHandle, fHandle
clear_done:
    mov edx, OFFSET strCleared
    call WriteString
    mov edx, OFFSET strWait
    call WriteString
    call ReadChar
    ret
ClearLeaderboard ENDP

ViewScores PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    call Clrscr

    mov edi, OFFSET sortBufferEasy
    mov ecx, MAX_RECORDS * RECORD_SIZE
    mov al, 0
    rep stosb

    mov edi, OFFSET sortBufferMed
    mov ecx, MAX_RECORDS * RECORD_SIZE
    mov al, 0
    rep stosb

    mov edi, OFFSET sortBufferHard
    mov ecx, MAX_RECORDS * RECORD_SIZE
    mov al, 0
    rep stosb

    mov edi, OFFSET rawBuffer
    mov ecx, MAX_RECORDS * RECORD_SIZE
    mov al, 0
    rep stosb

    mov countEasy,0
    mov countMed,0
    mov countHard,0

    INVOKE CreateFile,
           ADDR filename, GENERIC_READ, FILE_SHARE_READ, NULL,
           OPEN_ALWAYS, FILE_ATTRIBUTE_NORMAL, 0
    mov fHandle,eax
    cmp eax,INVALID_HANDLE_VALUE
    je VS_no_data

    INVOKE ReadFile, fHandle, ADDR rawBuffer, MAX_RECORDS*RECORD_SIZE, ADDR bytesRead, 0
    INVOKE CloseHandle, fHandle

    mov eax,bytesRead
    cmp eax,RECORD_SIZE
    jb VS_no_data

    mov ebx,RECORD_SIZE
    xor edx,edx
    div ebx

    cmp eax,0
    jle VS_no_data

    mov ecx,eax
    mov esi,OFFSET rawBuffer

VS_split_loop:
    cmp ecx,0
    je VS_split_done

    mov eax,DWORD PTR [esi+40]

    cmp eax,1
    je VS_copy_easy
    cmp eax,2
    je VS_copy_med
    cmp eax,3
    je VS_copy_hard
    jmp VS_next_record

VS_copy_easy:
    mov eax,countEasy
    cmp eax,MAX_RECORDS
    jae VS_next_record
    mov edi,OFFSET sortBufferEasy
    mov ebx,eax
    imul ebx,RECORD_SIZE
    add edi,ebx
    push ecx
    mov ecx,RECORD_SIZE/4
VS_ce_loop:
    mov edx,DWORD PTR [esi]
    mov DWORD PTR [edi],edx
    add esi,4
    add edi,4
    loop VS_ce_loop
    pop ecx
    inc countEasy
    sub esi,RECORD_SIZE
    jmp VS_next_record_fix

VS_copy_med:
    mov eax,countMed
    cmp eax,MAX_RECORDS
    jae VS_next_record
    mov edi,OFFSET sortBufferMed
    mov ebx,eax
    imul ebx,RECORD_SIZE
    add edi,ebx
    push ecx
    mov ecx,RECORD_SIZE/4
VS_cm_loop:
    mov edx,DWORD PTR [esi]
    mov DWORD PTR [edi],edx
    add esi,4
    add edi,4
    loop VS_cm_loop
    pop ecx
    inc countMed
    sub esi,RECORD_SIZE
    jmp VS_next_record_fix

VS_copy_hard:
    mov eax,countHard
    cmp eax,MAX_RECORDS
    jae VS_next_record
    mov edi,OFFSET sortBufferHard
    mov ebx,eax
    imul ebx,RECORD_SIZE
    add edi,ebx
    push ecx
    mov ecx,RECORD_SIZE/4
VS_ch_loop:
    mov edx,DWORD PTR [esi]
    mov DWORD PTR [edi],edx
    add esi,4
    add edi,4
    loop VS_ch_loop
    pop ecx
    inc countHard
    sub esi,RECORD_SIZE
    jmp VS_next_record_fix

VS_next_record_fix:
    add esi,RECORD_SIZE

VS_next_record:
    dec ecx
    jmp VS_split_loop

VS_split_done:
    INVOKE BubbleSortGeneric, countEasy, OFFSET sortBufferEasy
    INVOKE BubbleSortGeneric, countMed, OFFSET sortBufferMed
    INVOKE BubbleSortGeneric, countHard, OFFSET sortBufferHard

    mov edx, OFFSET strEasyHeader
    call WriteString
    mov edx, OFFSET strRankHeader
    call WriteString
    mov eax,OFFSET sortBufferEasy
    mov ebx,countEasy
    call PrintLeaderboardGeneric

    mov edx, OFFSET strMedHeader
    call WriteString
    mov edx, OFFSET strRankHeader
    call WriteString
    mov eax,OFFSET sortBufferMed
    mov ebx,countMed
    call PrintLeaderboardGeneric

    mov edx, OFFSET strHardHeader
    call WriteString
    mov edx, OFFSET strRankHeader
    call WriteString
    mov eax,OFFSET sortBufferHard
    mov ebx,countHard
    call PrintLeaderboardGeneric

    jmp VS_done

VS_no_data:
    mov edx, OFFSET strNoData
    call WriteString
    call Crlf

VS_done:
    mov edx, OFFSET strWait
    call WriteString
    call ReadChar

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
ViewScores ENDP

BubbleSortGeneric PROC uses eax ebx ecx edx esi edi, pCount:DWORD, pBuf:DWORD
    mov ecx,pCount
    cmp ecx,1
    jle BSG_done
    dec ecx

BSG_outer:
    cmp ecx,0
    je BSG_done

    mov esi,pBuf
    mov ebx,ecx

BSG_inner:
    mov eax,DWORD PTR [esi+32]
    mov edx,DWORD PTR [esi+64+32]
    cmp eax,edx
    jl BSG_swap
    jg BSG_no_swap

    mov eax,DWORD PTR [esi+36]
    mov edx,DWORD PTR [esi+64+36]
    cmp eax,edx
    jl BSG_swap
    jmp BSG_no_swap

BSG_swap:
    push ecx
    push esi
    push edi
    mov edi,esi
    add edi,64
    mov ecx,16
BSG_swloop:
    mov eax,DWORD PTR [esi]
    mov edx,DWORD PTR [edi]
    mov DWORD PTR [esi],edx
    mov DWORD PTR [edi],eax
    add esi,4
    add edi,4
    loop BSG_swloop
    pop edi
    pop esi
    pop ecx

BSG_no_swap:
    add esi,64
    dec ebx
    cmp ebx,0
    jg BSG_inner

    dec ecx
    jmp BSG_outer

BSG_done:
    ret
BubbleSortGeneric ENDP

PrintLeaderboardGeneric PROC uses eax ebx ecx edx esi edi
    mov esi, eax
    mov ecx, ebx
    
    cmp ecx, 0
    jle PLG_done
    
    mov ebx, 1

PLG_loop:
    cmp ecx, 0
    jle PLG_done

    push ebx
    mov eax, ebx
    cmp eax, 9
    jg  PLG_rank_two
    mov al, ' '
    call WriteChar
PLG_rank_two:
    pop ebx
    push ebx
    mov eax, ebx
    call WriteDec
    pop ebx
    
    mov al, '.'
    call WriteChar
    mov al, ' '
    call WriteChar

    mov edx, esi
    push ebx
    push ecx
    call StrLength
    mov edi, eax
    pop ecx
    pop ebx
    
    cmp edi, 26
    jle PLG_name_len_ok
    mov edi, 26
PLG_name_len_ok:

    mov edx, esi
    push edi
    mov eax, edi
    push eax
PLG_name_chars:
    cmp edi, 0
    je  PLG_name_pad
    mov al, [edx]
    cmp al, 0
    je  PLG_name_pad
    push edx
    call WriteChar
    pop edx
    inc edx
    dec edi
    jmp PLG_name_chars

PLG_name_pad:
    pop eax
    push edx
    mov edx, 26
    sub edx, eax
    cmp edx, 0
    jle PLG_after_name
PLG_pad_loop:
    push edx
    mov al, ' '
    call WriteChar
    pop edx
    dec edx
    cmp edx, 0
    jg PLG_pad_loop

PLG_after_name:
    pop edx
    pop edi
    mov al, ' '
    call WriteChar

    push eax
    mov eax, [esi + 32]
    cmp eax, 9
    jg  PLG_wpm_2
    push eax
    mov al, ' '
    call WriteChar
    pop eax
PLG_wpm_2:
    cmp eax, 99
    jg  PLG_wpm_3
    push eax
    mov al, ' '
    call WriteChar
    pop eax
PLG_wpm_3:
    cmp eax, 999
    jg  PLG_wpm_4
    push eax
    mov al, ' '
    call WriteChar
    pop eax
PLG_wpm_4:
    call WriteDec
    pop eax

    mov al, ' '
    call WriteChar

    push eax
    mov eax, [esi + 36]
    cmp eax, 9
    jg  PLG_acc_2
    push eax
    mov al, ' '
    call WriteChar
    pop eax
PLG_acc_2:
    cmp eax, 99
    jg  PLG_acc_3
    push eax
    mov al, ' '
    call WriteChar
    pop eax
PLG_acc_3:
    call WriteDec
    mov al, '%'
    call WriteChar
    pop eax

    call Crlf

    add esi, RECORD_SIZE
    inc ebx
    dec ecx
    jmp PLG_loop

PLG_done:
    ret
PrintLeaderboardGeneric ENDP

SelectTheme PROC
    call Clrscr
    mov edx, OFFSET strThemes
    call WriteString
    call ReadDec
    
    cmp eax, 1
    je color_1
    cmp eax, 2
    je color_2
    cmp eax, 3
    je color_3
    cmp eax, 4
    je color_4
    ret
    
color_1:
    mov currentColor, 7
    ret
color_2:
    mov currentColor, 10
    ret
color_3:
    mov currentColor, 11
    ret
color_4:
    mov currentColor, 12
    ret
SelectTheme ENDP

ApplyTheme PROC
    mov eax, currentColor
    call SetTextColor
    ret
ApplyTheme ENDP

END main