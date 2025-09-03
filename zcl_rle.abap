*------------------------------------------------------------------
*  Program Name: ZHA_EX_RLE
*  Date   : 02.09.2025        Author : USERHA-Hakan Arslan
*
*  Comment:
*          Run-length encoding (RLE) is a simple form of data compression,
*  where runs (consecutive data elements) are replaced by just one data value
*  and count.
*
*------------------------------------------------------------------
report zha_ex_rle.


class zcl_rle definition  create public .

  public section.
    methods encode importing input         type c
                   returning value(result) type string.

    methods decode importing input         type c
                   returning value(result) type string.

    types:begin of word,
            char type c length 1,
            mal  type i,
          end of word.
    data: mt_word type standard table of word.

endclass.

class zcl_rle implementation.
  method encode.

    if strlen( input ) = 0.
      result = ''.
      return.
    endif.

    describe field input length data(lv_length) in character mode.
    data: charat type c length 1.
    data(tabix) = 1.

    clear mt_word.
    while lv_length > 0.
      data(counter) = sy-index - 1.
      charat = input+counter(1).

      if mt_word is initial.
        insert value #( char = charat  mal = 1 ) into table mt_word.
      elseif charat = mt_word[ tabix ]-char.
        mt_word[ tabix ]-mal = mt_word[ tabix ]-mal + 1.

      else.
        insert value #( char = charat  mal = 1 ) into table mt_word.
        add 1 to tabix.
      endif.
      lv_length = lv_length - 1.
    endwhile.

    loop at mt_word into data(wa).
      result = result && cond #(
                    when wa-mal = 1 and wa-char = ' ' then | |
                    when wa-mal = 1 then wa-char
                    when wa-mal > 1 and wa-char = ' ' then |{ wa-mal } |
                    else |{ wa-mal }{ wa-char }| ).
    endloop.
  endmethod.

  method decode.
    if strlen( input ) = 0.
      result = ''.
      return.
    endif.

    describe field input length data(lv_length) in character mode.
    data: buffer type string,
          charat type char1.

    while lv_length > 0.
      data(counter) = sy-index - 1.
      charat = input+counter(1).


      if charat co '0123456789'.
        buffer = buffer && charat.
      else.
        buffer = cond #( when buffer is initial then '1' else buffer ).
        do buffer times.
          result = result && switch #( charat
                                 when space then | |
                                 else |{ charat }| ).
        enddo.
        clear buffer.
      endif.

      lv_length = lv_length - 1.
    endwhile.
  endmethod.
endclass.

start-of-selection.
  data(rle) = new zcl_rle( ).

  write /: xsdbool( rle->decode( '' ) = '' ).
  write /: rle->decode( '2A3B4C' ) .
  write /: rle->decode( '12WB12W3B24WB' ) .
  write /: rle->decode( '2 hs2q q2w2 ' ) .
  write /: rle->decode( 'zzz ZZ  zZ' ) .

  write /: xsdbool( rle->encode( '' ) = '' ).
  write /: rle->encode( 'XYZ' ) .
  write /: rle->encode( 'AABBBCCCC' ) .
  write /: rle->encode( 'WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB' ) .
  write /: rle->encode( '  hsqq qww  ' ) .
  write /: rle->encode( 'aabbbcccc' ) .
