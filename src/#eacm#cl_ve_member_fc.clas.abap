CLASS /eacm/cl_ve_member_fc DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS /EACM/CL_VE_MEMBER_FC IMPLEMENTATION.


  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF line_exists( it_requested_calc_elements[ table_line = 'MEMBERFIELDCONTROL' ] ).
      APPEND 'MEMBERUUID' TO et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.


  METHOD if_sadl_exit_calc_element_read~calculate.
    CHECK it_original_data IS NOT INITIAL.

    TYPES: BEGIN OF ty_uuid_check,
             member_uuid TYPE sysuuid_x16,
           END OF ty_uuid_check.
    DATA: lt_uuids TYPE STANDARD TABLE OF ty_uuid_check.

    " Collect MemberUuids from original data
    LOOP AT it_original_data ASSIGNING FIELD-SYMBOL(<orig>).
      ASSIGN COMPONENT 'MEMBERUUID' OF STRUCTURE <orig> TO FIELD-SYMBOL(<uuid>).
      IF sy-subrc = 0 AND <uuid> IS NOT INITIAL.
        APPEND VALUE ty_uuid_check( member_uuid = <uuid> ) TO lt_uuids.
      ENDIF.
    ENDLOOP.

    " Check which UUIDs exist in persistent table
    DATA: lt_existing TYPE SORTED TABLE OF sysuuid_x16 WITH UNIQUE KEY table_line.
    IF lt_uuids IS NOT INITIAL.
      SELECT member_uuid FROM /eacm/zprsc
        FOR ALL ENTRIES IN @lt_uuids
        WHERE member_uuid = @lt_uuids-member_uuid
        INTO TABLE @DATA(lt_db).
      lt_existing = VALUE #( FOR db IN lt_db ( db-member_uuid ) ).
    ENDIF.

    " Set field control: 1 = readonly, 7 = editable
    DATA(lv_index) = 0.
    LOOP AT ct_calculated_data ASSIGNING FIELD-SYMBOL(<calc>).
      lv_index += 1.
      READ TABLE it_original_data INDEX lv_index ASSIGNING <orig>.
      IF sy-subrc <> 0. CONTINUE. ENDIF.

      ASSIGN COMPONENT 'MEMBERUUID' OF STRUCTURE <orig> TO <uuid>.
      ASSIGN COMPONENT 'MEMBERFIELDCONTROL' OF STRUCTURE <calc> TO FIELD-SYMBOL(<fc>).
      IF sy-subrc = 0.
        IF <uuid> IS NOT INITIAL AND line_exists( lt_existing[ table_line = <uuid> ] ).
          <fc> = 1. " readonly - record exists in DB
        ELSE.
          <fc> = 7. " editable - new record
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
