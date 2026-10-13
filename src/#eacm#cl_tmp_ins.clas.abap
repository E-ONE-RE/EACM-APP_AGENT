CLASS /eacm/cl_tmp_ins DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
protected section.
private section.
ENDCLASS.



CLASS /EACM/CL_TMP_INS IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: ls TYPE /eacm/prcn,
          lt TYPE TABLE OF /eacm/prcn.

    GET TIME STAMP FIELD DATA(lv_ts).
    DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    ls-zcdaz = '123456'.
    ls-bukrs = 'S100'.
    ls-zstre = ''.
    ls-waers = 'EUR'.
    ls-erdat = lv_date.
    ls-created_by = lv_user.
    ls-created_at = lv_ts.
    ls-changed_by = lv_user.
    ls-changed_at = lv_ts.
    ls-local_last_changed_at = lv_ts.

    ls-zcdco = 'CN0001'.
    ls-ztman = '01'.
    ls-zdtin = '20260101'.
    ls-zdtfi = '20261231'.
    APPEND ls TO lt.

    ls-zcdco = 'CN0002'.
    ls-ztman = '02'.
    ls-zdtin = '20260401'.
    ls-zdtfi = '20270331'.
    ls-vkorg = '1000'.
    ls-vtweg = '10'.
    APPEND ls TO lt.

    ls-zcdco = 'CN0003'.
    ls-ztman = '01'.
    ls-zdtin = '20250101'.
    ls-zdtfi = '20251231'.
    ls-zstre = 'A'.
    ls-vkorg = ''.
    ls-vtweg = ''.
    APPEND ls TO lt.

    " Also insert for AGENT1 if not exists
    ls-zcdaz = 'AGENT1'.
    ls-zstre = ''.
    ls-vkorg = ''.
    ls-vtweg = ''.

    ls-zcdco = 'CN0001'.
    ls-ztman = '01'.
    ls-zdtin = '20260101'.
    ls-zdtfi = '20261231'.
    APPEND ls TO lt.

    ls-zcdco = 'CN0002'.
    ls-ztman = '02'.
    ls-zdtin = '20260401'.
    ls-zdtfi = '20270331'.
    ls-vkorg = '1000'.
    ls-vtweg = '10'.
    APPEND ls TO lt.

    ls-zcdco = 'CN0003'.
    ls-ztman = '01'.
    ls-zdtin = '20250101'.
    ls-zdtfi = '20251231'.
    ls-zstre = 'A'.
    ls-vkorg = ''.
    ls-vtweg = ''.
    APPEND ls TO lt.

    INSERT /eacm/prcn FROM TABLE @lt ACCEPTING DUPLICATE KEYS.
    out->write( |Inserted { sy-dbcnt } contracts (duplicates skipped)| ).
  ENDMETHOD.
ENDCLASS.
