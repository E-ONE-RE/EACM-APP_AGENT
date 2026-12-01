CLASS lhc_zpraa DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS suspend FOR MODIFY
      IMPORTING keys FOR ACTION zpraa~suspend RESULT result.
    METHODS reactivate FOR MODIFY
      IMPORTING keys FOR ACTION zpraa~reactivate RESULT result.
    METHODS cancel FOR MODIFY
      IMPORTING keys FOR ACTION zpraa~cancel RESULT result.
    METHODS validatevaliditydate FOR VALIDATE ON SAVE
      IMPORTING keys FOR zpraa~validatevaliditydate.
    METHODS validateagentfields FOR VALIDATE ON SAVE
      IMPORTING keys FOR zpraa~validateagentfields.
    METHODS validatemembers FOR VALIDATE ON SAVE
      IMPORTING keys FOR zpraa~validatemembers.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zpraa RESULT result.
    METHODS setAgentNames FOR DETERMINE ON MODIFY
       keys FOR zpraa~setAgentNames.
ENDCLASS.

CLASS lhc_zpraa IMPLEMENTATION.

  METHOD suspend.
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
      FIELDS ( zstre )
      WITH CORRESPONDING #( keys )
      RESULT DATA(agents).

    LOOP AT agents INTO DATA(agent).
      IF agent-zstre IS INITIAL.
        MODIFY ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
          ENTITY zpraa
          UPDATE FIELDS ( zstre )
          WITH VALUE #( ( %tky = agent-%tky  zstre = 'S' ) )
          REPORTED DATA(reported_modify).
      ELSE.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Only active agents can be suspended' )
        ) TO reported-zpraa.
      ENDIF.
    ENDLOOP.

    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(result_agents).
    result = VALUE #( FOR ag IN result_agents ( %tky = ag-%tky %param = ag ) ).
  ENDMETHOD.

  METHOD reactivate.
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
      FIELDS ( zstre )
      WITH CORRESPONDING #( keys )
      RESULT DATA(agents).

    LOOP AT agents INTO DATA(agent).
      IF agent-zstre = 'S'.
        MODIFY ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
          ENTITY zpraa
          UPDATE FIELDS ( zstre )
          WITH VALUE #( ( %tky = agent-%tky  zstre = '' ) )
          REPORTED DATA(reported_modify).
      ELSE.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Only suspended agents can be reactivated' )
        ) TO reported-zpraa.
      ENDIF.
    ENDLOOP.

    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(result_agents).
    result = VALUE #( FOR ag IN result_agents ( %tky = ag-%tky %param = ag ) ).
  ENDMETHOD.

  METHOD cancel.
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
      FIELDS ( zstre )
      WITH CORRESPONDING #( keys )
      RESULT DATA(agents).

    LOOP AT agents INTO DATA(agent).
      IF agent-zstre <> 'A'.
        MODIFY ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
          ENTITY zpraa
          UPDATE FIELDS ( zstre )
          WITH VALUE #( ( %tky = agent-%tky  zstre = 'A' ) )
          REPORTED DATA(reported_modify).
      ELSE.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Agent is already cancelled' )
        ) TO reported-zpraa.
      ENDIF.
    ENDLOOP.

    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(result_agents).
    result = VALUE #( FOR ag IN result_agents ( %tky = ag-%tky %param = ag ) ).
  ENDMETHOD.

  METHOD validatevaliditydate.
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
      FIELDS ( zcdaz erdat )
      WITH CORRESPONDING #( keys )
      RESULT DATA(agents).

    LOOP AT agents INTO DATA(agent).
      SELECT MAX( erdat ) FROM /eacm/zpraa
        WHERE zcdaz = @agent-zcdaz
          AND zstre <> 'A'
          AND erdat <> @agent-erdat
        INTO @DATA(max_date).

      IF max_date IS NOT INITIAL AND agent-erdat <= max_date.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text = |Validity date must be greater than { max_date }| )
          %element-erdat = if_abap_behv=>mk-on
        ) TO reported-zpraa.
        APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateagentfields.
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
      FIELDS ( zcdaz ztpag ztsoc zsena vkbur vkgrp Vkorg Kunnr Lifnr )
      WITH CORRESPONDING #( keys )
      RESULT DATA(agents).

    LOOP AT agents INTO DATA(agent).

      "verifica degli ultimi 4 caratteri
     IF agent-Zcdaz IS NOT INITIAL AND agent-Vkorg IS NOT INITIAL AND strlen( agent-zcdaz ) > 4.
      DATA(zcdaz_length) = strlen( agent-zcdaz ) - 4.
      IF agent-zcdaz+zcdaz_length <> agent-Vkorg.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Agent code does not contain S.Org. in its last 4 characters.' )
          %element-ztsoc = if_abap_behv=>mk-on
        ) TO reported-zpraa.
        APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
      ENDIF.
    ENDIF.

      IF agent-ztpag IS NOT INITIAL.
        SELECT SINGLE @abap_true FROM /eacm/zpr02
          WHERE ztpag = @agent-ztpag
          INTO @DATA(ztpag_exists).
        IF ztpag_exists <> abap_true.
          APPEND VALUE #(
            %tky = agent-%tky
            %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                          text = |Agent type { agent-ztpag } does not exist| )
            %element-ztpag = if_abap_behv=>mk-on
          ) TO reported-zpraa.
          APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
        ENDIF.
        CLEAR ztpag_exists.
      ENDIF.

      IF agent-ztsoc IS NOT INITIAL.
        SELECT SINGLE @abap_true FROM /eacm/zpr03
          WHERE ztsoc = @agent-ztsoc
          INTO @DATA(ztsoc_exists).
        IF ztsoc_exists <> abap_true.
          APPEND VALUE #(
            %tky = agent-%tky
            %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                          text = |Company type { agent-ztsoc } does not exist| )
            %element-ztsoc = if_abap_behv=>mk-on
          ) TO reported-zpraa.
          APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
        ENDIF.
        CLEAR ztsoc_exists.
      ENDIF.

      IF agent-zsena IS NOT INITIAL AND agent-ztsoc IS INITIAL.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Company Type is required when Enasarco Subject is set' )
          %element-ztsoc = if_abap_behv=>mk-on
        ) TO reported-zpraa.
        APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
      ENDIF.

      if agent-Vkorg is INITIAL.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Sales Org. Mandatory' )
          %element-ztsoc = if_abap_behv=>mk-on
        ) TO reported-zpraa.
        APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
      endif.

      if agent-Kunnr is INITIAL.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Customer Mandatory' )
          %element-ztsoc = if_abap_behv=>mk-on
        ) TO reported-zpraa.
        APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
      endif.

      if agent-Lifnr is INITIAL.
        APPEND VALUE #(
          %tky = agent-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Supplier Mandatory' )
          %element-ztsoc = if_abap_behv=>mk-on
        ) TO reported-zpraa.
        APPEND VALUE #( %tky = agent-%tky ) TO failed-zpraa.
      endif.

    ENDLOOP.
  ENDMETHOD.

  METHOD validatemembers.
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa BY \_member
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(members).

    IF members IS INITIAL.
      RETURN.
    ENDIF.

    " --- Mandatory field checks ---
    LOOP AT members INTO DATA(member).
      IF member-name1 IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Name is required' )
          %element-name1 = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-stcd1 IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Tax Code is required' )
          %element-stcd1 = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zppar IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Participation percentage is required' )
          %element-zppar = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zdtin IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Entry date is required' )
          %element-zdtin = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zdtfi IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'End date is required' )
          %element-zdtfi = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zmena IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'ENASARCO register is required' )
          %element-zmena = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zdtin IS NOT INITIAL AND member-zdtfi IS NOT INITIAL
         AND member-zdtin > member-zdtfi.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Entry date must not be greater than end date' )
          %element-zdtin = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.
    ENDLOOP.

    " --- Total shareholding check per date period ---
    TYPES: BEGIN OF ty_period_key,
             zcdaz TYPE /eacm/zcdaz,
             erdat TYPE /eacm/zerdat,
             zdtin TYPE /eacm/zdtin,
             zdtfi TYPE /eacm/zdtfi,
           END OF ty_period_key.
    DATA: lt_periods TYPE SORTED TABLE OF ty_period_key WITH UNIQUE KEY zcdaz erdat zdtin zdtfi.
    LOOP AT members INTO member WHERE zdtin IS NOT INITIAL AND zdtfi IS NOT INITIAL.
      INSERT VALUE #( zcdaz = member-zcdaz erdat = member-erdat
                      zdtin = member-zdtin zdtfi = member-zdtfi ) INTO TABLE lt_periods.
    ENDLOOP.

    LOOP AT lt_periods INTO DATA(period_key).
      DATA(lv_total) = CONV decfloat16( 0 ).
      LOOP AT members INTO member WHERE zcdaz = period_key-zcdaz AND erdat = period_key-erdat
                                    AND zdtin = period_key-zdtin AND zdtfi = period_key-zdtfi.
        lv_total = lv_total + member-zppar.
      ENDLOOP.

      IF lv_total <> 100 AND lv_total <> 0.
        LOOP AT members INTO member WHERE zcdaz = period_key-zcdaz AND erdat = period_key-erdat
                                      AND zdtin = period_key-zdtin AND zdtfi = period_key-zdtfi.
          APPEND VALUE #(
            %tky = member-%tky
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Shareholding for period { period_key-zdtin } - { period_key-zdtfi } must equal 100% (current: { lv_total }%)| )
            %element-zppar = if_abap_behv=>mk-on
          ) TO reported-zprsc.
          APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    result-%create = if_abap_behv=>auth-allowed.
    result-%update = if_abap_behv=>auth-allowed.
    result-%delete = if_abap_behv=>auth-allowed.
  ENDMETHOD.

  METHOD setAgentNames.

    "Legge KUNNR dal buffer RAP, quindi funziona anche sul draft
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
        FIELDS ( Lifnr )
        WITH CORRESPONDING #( keys )
      RESULT DATA(agents).

    IF agents IS INITIAL.
      RETURN.
    ENDIF.

*    SORT customers BY kunnr.

    LOOP AT agents ASSIGNING FIELD-SYMBOL(<agent>).

      <agent>-Lifnr = |{ <agent>-Lifnr ALPHA = IN }|.

      "Versione per S/4HANA on-premise/private cloud
      SELECT SINGLE FROM /eacm/bp_cache
        FIELDS business_partner, first_name, last_name
        WHERE business_partner = @<agent>-lifnr "@<agent>-kunnr
        INTO @DATA(lv_customers).
      IF sy-subrc = 0.
        <agent>-name1 = lv_customers-first_name && lv_customers-last_name.
*        <agent>-name2 = lv_customers-name2.
      ENDIF.

    ENDLOOP.

    "Aggiorna il buffer transazionale RAP, non direttamente la tabella
    MODIFY ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa
        UPDATE FIELDS ( name1 )
        WITH CORRESPONDING #( agents ).

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zprsc DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zprsc RESULT result.
    METHODS setmemberentrydate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zprsc~setmemberentrydate.
    METHODS validatememberfields FOR VALIDATE ON SAVE
      IMPORTING keys FOR zprsc~validatememberfields.
ENDCLASS.

CLASS lhc_zprsc IMPLEMENTATION.

  METHOD get_instance_features.
    " Read member records with fields needed for period logic
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zprsc
      FIELDS ( memberuuid zcdaz erdat zdtfi )
      WITH CORRESPONDING #( keys )
      RESULT DATA(members).

    " --- Determine which members exist in persistent table (saved vs new) ---
    TYPES: BEGIN OF ty_db_member,
             member_uuid TYPE sysuuid_x16,
             zdtfi       TYPE /eacm/zdtfi,
           END OF ty_db_member.
    DATA: lt_db_members TYPE SORTED TABLE OF ty_db_member WITH UNIQUE KEY member_uuid.

    DATA: lt_uuids TYPE STANDARD TABLE OF sysuuid_x16.
    LOOP AT members INTO DATA(member) WHERE memberuuid IS NOT INITIAL.
      APPEND member-memberuuid TO lt_uuids.
    ENDLOOP.

    IF lt_uuids IS NOT INITIAL.
      SELECT member_uuid, zdtfi FROM /eacm/zprsc
        FOR ALL ENTRIES IN @lt_uuids
        WHERE member_uuid = @lt_uuids-table_line
        INTO TABLE @lt_db_members.
    ENDIF.

    " --- Determine max end date per agent/validity to distinguish past vs current ---
    TYPES: BEGIN OF ty_agent_key,
             zcdaz TYPE /eacm/zcdaz,
             erdat TYPE /eacm/zerdat,
           END OF ty_agent_key.
    DATA: lt_agent_keys TYPE SORTED TABLE OF ty_agent_key WITH UNIQUE KEY zcdaz erdat.
    LOOP AT members INTO member.
      INSERT VALUE #( zcdaz = member-zcdaz erdat = member-erdat ) INTO TABLE lt_agent_keys.
    ENDLOOP.

    " Fetch all end dates per agent and compute max in ABAP
    TYPES: BEGIN OF ty_all_dtfi,
             zcdaz TYPE /eacm/zcdaz,
             erdat TYPE /eacm/zerdat,
             zdtfi TYPE /eacm/zdtfi,
           END OF ty_all_dtfi.
    DATA: lt_all_dtfi TYPE STANDARD TABLE OF ty_all_dtfi.

    IF lt_agent_keys IS NOT INITIAL.
      SELECT zcdaz, erdat, zdtfi FROM /eacm/zprsc
        FOR ALL ENTRIES IN @lt_agent_keys
        WHERE zcdaz = @lt_agent_keys-zcdaz
          AND erdat = @lt_agent_keys-erdat
        INTO TABLE @lt_all_dtfi.
    ENDIF.

    " Build max end date lookup
    TYPES: BEGIN OF ty_max_dtfi,
             zcdaz     TYPE /eacm/zcdaz,
             erdat     TYPE /eacm/zerdat,
             max_zdtfi TYPE /eacm/zdtfi,
           END OF ty_max_dtfi.
    DATA: lt_max_dtfi TYPE SORTED TABLE OF ty_max_dtfi WITH UNIQUE KEY zcdaz erdat.

    LOOP AT lt_all_dtfi INTO DATA(ls_dtfi).
      READ TABLE lt_max_dtfi WITH KEY zcdaz = ls_dtfi-zcdaz erdat = ls_dtfi-erdat
        ASSIGNING FIELD-SYMBOL(<max>).
      IF sy-subrc = 0.
        IF ls_dtfi-zdtfi > <max>-max_zdtfi.
          <max>-max_zdtfi = ls_dtfi-zdtfi.
        ENDIF.
      ELSE.
        INSERT VALUE #( zcdaz = ls_dtfi-zcdaz erdat = ls_dtfi-erdat
                        max_zdtfi = ls_dtfi-zdtfi ) INTO TABLE lt_max_dtfi.
      ENDIF.
    ENDLOOP.

    " --- Build result with 3-level field control ---
    DATA: lv_ro TYPE abp_behv_field_ctrl VALUE if_abap_behv=>fc-f-read_only,
          lv_un TYPE abp_behv_field_ctrl VALUE if_abap_behv=>fc-f-unrestricted.

    LOOP AT members INTO member.
      APPEND INITIAL LINE TO result ASSIGNING FIELD-SYMBOL(<res>).
      <res>-%tky = member-%tky.

      READ TABLE lt_db_members WITH KEY member_uuid = member-memberuuid
        INTO DATA(ls_db).
      IF sy-subrc <> 0.
        " === NEW record (not yet saved) - all fields editable ===
        <res>-%field-zmena  = lv_un.
        <res>-%field-name1  = lv_un.
        <res>-%field-name2  = lv_un.
        <res>-%field-zdtna  = lv_un.
        <res>-%field-zluna  = lv_un.
        <res>-%field-land1  = lv_un.
        <res>-%field-bland  = lv_un.
        <res>-%field-zsess  = lv_un.
        <res>-%field-stcd1  = lv_un.
        <res>-%field-zppar  = lv_un.
        <res>-%field-zdtin  = lv_un.
        <res>-%field-zdtfi  = lv_un.
        <res>-%field-zstre  = lv_un.
      ELSE.
        " Saved record - check if past or current period
        READ TABLE lt_max_dtfi WITH KEY zcdaz = member-zcdaz erdat = member-erdat
          INTO DATA(ls_max).
        IF sy-subrc = 0 AND ls_db-zdtfi < ls_max-max_zdtfi.
          " === PAST period - all fields readonly ===
          <res>-%field-zmena  = lv_ro.
          <res>-%field-name1  = lv_ro.
          <res>-%field-name2  = lv_ro.
          <res>-%field-zdtna  = lv_ro.
          <res>-%field-zluna  = lv_ro.
          <res>-%field-land1  = lv_ro.
          <res>-%field-bland  = lv_ro.
          <res>-%field-zsess  = lv_ro.
          <res>-%field-stcd1  = lv_ro.
          <res>-%field-zppar  = lv_ro.
          <res>-%field-zdtin  = lv_ro.
          <res>-%field-zdtfi  = lv_ro.
          <res>-%field-zstre  = lv_ro.
        ELSE.
          " === CURRENT period - key fields readonly, rest editable ===
          <res>-%field-zmena  = lv_ro.
          <res>-%field-zppar  = lv_ro.
          <res>-%field-zdtin  = lv_ro.
          <res>-%field-name1  = lv_un.
          <res>-%field-name2  = lv_un.
          <res>-%field-zdtna  = lv_un.
          <res>-%field-zluna  = lv_un.
          <res>-%field-land1  = lv_un.
          <res>-%field-bland  = lv_un.
          <res>-%field-zsess  = lv_un.
          <res>-%field-stcd1  = lv_un.
          <res>-%field-zdtfi  = lv_un.
          <res>-%field-zstre  = lv_un.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD setmemberentrydate.
    " Read newly created members
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zprsc
      FIELDS ( zcdaz erdat zdtin )
      WITH CORRESPONDING #( keys )
      RESULT DATA(members).

    LOOP AT members INTO DATA(member) WHERE zdtin IS INITIAL.
      " Find the latest end date from existing saved members for this agent
      SELECT MAX( zdtfi ) FROM /eacm/zprsc
        WHERE zcdaz = @member-zcdaz
          AND erdat = @member-erdat
        INTO @DATA(max_end_date).

      DATA(lv_entry_date) = CONV /eacm/zdtin( '00000000' ).
      IF max_end_date IS NOT INITIAL.
        " New structure starts the day after the latest end date
        lv_entry_date = max_end_date + 1.
      ELSE.
        " No existing members - use today's date
        lv_entry_date = cl_abap_context_info=>get_system_date( ).
      ENDIF.

      " Set the entry date
      MODIFY ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
        ENTITY zprsc
        UPDATE FIELDS ( zdtin )
        WITH VALUE #( ( %tky = member-%tky  zdtin = lv_entry_date ) )
        REPORTED DATA(reported_modify).
    ENDLOOP.
  ENDMETHOD.

  METHOD validatememberfields.
    " Read modified members
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zprsc
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(members).

    IF members IS INITIAL.
      RETURN.
    ENDIF.

    " --- Mandatory field checks ---
    LOOP AT members INTO DATA(member).
      IF member-name1 IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Name is required' )
          %element-name1 = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-stcd1 IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Tax Code is required' )
          %element-stcd1 = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zppar IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Participation percentage is required' )
          %element-zppar = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zdtin IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Entry date is required' )
          %element-zdtin = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zdtfi IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'End date is required' )
          %element-zdtfi = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zmena IS INITIAL.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'ENASARCO register is required' )
          %element-zmena = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.

      IF member-zdtin IS NOT INITIAL AND member-zdtfi IS NOT INITIAL
         AND member-zdtin > member-zdtfi.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = 'Entry date must not be greater than end date' )
          %element-zdtin = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
      ENDIF.
    ENDLOOP.

    " --- Tax code must be unique within a date period ---
    " Read all siblings for cross-check
    TYPES: BEGIN OF ty_agent_key_tc,
             zcdaz TYPE /eacm/zcdaz,
             erdat TYPE /eacm/zerdat,
           END OF ty_agent_key_tc.
    DATA: lt_ak_tc TYPE SORTED TABLE OF ty_agent_key_tc WITH UNIQUE KEY zcdaz erdat.
    LOOP AT members INTO member.
      INSERT VALUE #( zcdaz = member-zcdaz erdat = member-erdat ) INTO TABLE lt_ak_tc.
    ENDLOOP.

    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa BY \_member
      ALL FIELDS
*      WITH VALUE #( FOR ak_tc IN lt_ak_tc ( zcdaz = ak_tc-zcdaz erdat = ak_tc-erdat ) )
      WITH VALUE #( FOR ak_tc IN lt_ak_tc ( zcdaz = ak_tc-zcdaz ) )
      RESULT DATA(all_members_tc).

    LOOP AT members INTO member WHERE stcd1 IS NOT INITIAL
                                  AND zdtin IS NOT INITIAL AND zdtfi IS NOT INITIAL.
      LOOP AT all_members_tc INTO DATA(other_tc)
        WHERE zcdaz = member-zcdaz AND erdat = member-erdat
          AND zdtin = member-zdtin AND zdtfi = member-zdtfi
          AND stcd1 = member-stcd1
          AND memberuuid <> member-memberuuid.
        APPEND VALUE #(
          %tky = member-%tky
          %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                        text = |Tax code { member-stcd1 } already exists in period { member-zdtin } - { member-zdtfi }| )
          %element-stcd1 = if_abap_behv=>mk-on
        ) TO reported-zprsc.
        APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
        EXIT.
      ENDLOOP.
    ENDLOOP.

    " --- Protect saved records: Zmena, Zppar, Zdtin cannot be changed ---
    DATA: lt_uuids TYPE RANGE OF sysuuid_x16.
    LOOP AT members INTO member WHERE memberuuid IS NOT INITIAL.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = member-memberuuid ) TO lt_uuids.
    ENDLOOP.

    IF lt_uuids IS NOT INITIAL.
      SELECT member_uuid, zmena, zppar, zdtin, zdtfi
        FROM /eacm/zprsc
        FOR ALL ENTRIES IN @members
        WHERE member_uuid = @members-memberuuid
        INTO TABLE @DATA(lt_db_members).

      LOOP AT members INTO member.
        READ TABLE lt_db_members INTO DATA(ls_db)
          WITH KEY member_uuid = member-memberuuid.
        IF sy-subrc = 0.
          " Record exists in DB - check if protected fields were changed
          IF member-zmena <> ls_db-zmena.
            APPEND VALUE #(
              %tky = member-%tky
              %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                            text = 'ENASARCO register cannot be changed on saved members. Create a new member instead.' )
              %element-zmena = if_abap_behv=>mk-on
            ) TO reported-zprsc.
            APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
          ENDIF.
          IF member-zppar <> ls_db-zppar.
            APPEND VALUE #(
              %tky = member-%tky
              %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                            text = 'Shareholding cannot be changed on saved members. Create a new member instead.' )
              %element-zppar = if_abap_behv=>mk-on
            ) TO reported-zprsc.
            APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
          ENDIF.
          IF member-zdtin <> ls_db-zdtin.
            APPEND VALUE #(
              %tky = member-%tky
              %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                            text = 'Entry date cannot be changed on saved members. Create a new member instead.' )
              %element-zdtin = if_abap_behv=>mk-on
            ) TO reported-zprsc.
            APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
          ENDIF.
          " Zdtfi (end date) CAN be changed on saved members - no check needed
        ENDIF.
      ENDLOOP.
    ENDIF.

    " --- Cross-member checks: read ALL siblings via parent ---
    TYPES: BEGIN OF ty_agent_key,
             zcdaz TYPE /eacm/zcdaz,
             erdat TYPE /eacm/zerdat,
           END OF ty_agent_key.
    DATA: lt_agent_keys TYPE SORTED TABLE OF ty_agent_key WITH UNIQUE KEY zcdaz erdat.
    LOOP AT members INTO member.
      INSERT VALUE #( zcdaz = member-zcdaz erdat = member-erdat ) INTO TABLE lt_agent_keys.
    ENDLOOP.

    " Read all members for affected agents
    READ ENTITIES OF /eacm/i_zpraa IN LOCAL MODE
      ENTITY zpraa BY \_member
      ALL FIELDS
*      WITH VALUE #( FOR ak IN lt_agent_keys ( zcdaz = ak-zcdaz erdat = ak-erdat ) )
      WITH VALUE #( FOR ak IN lt_agent_keys ( zcdaz = ak-zcdaz ) )
      RESULT DATA(all_members).

    " --- Total shareholding check per date period ---
    TYPES: BEGIN OF ty_period_key,
             zcdaz TYPE /eacm/zcdaz,
             erdat TYPE /eacm/zerdat,
             zdtin TYPE /eacm/zdtin,
             zdtfi TYPE /eacm/zdtfi,
           END OF ty_period_key.
    DATA: lt_periods TYPE SORTED TABLE OF ty_period_key WITH UNIQUE KEY zcdaz erdat zdtin zdtfi.
    LOOP AT all_members INTO member WHERE zdtin IS NOT INITIAL AND zdtfi IS NOT INITIAL.
      INSERT VALUE #( zcdaz = member-zcdaz erdat = member-erdat
                      zdtin = member-zdtin zdtfi = member-zdtfi ) INTO TABLE lt_periods.
    ENDLOOP.

    LOOP AT lt_periods INTO DATA(period_key).
      DATA(lv_total) = CONV decfloat16( 0 ).
      LOOP AT all_members INTO member WHERE zcdaz = period_key-zcdaz AND erdat = period_key-erdat
                                        AND zdtin = period_key-zdtin AND zdtfi = period_key-zdtfi.
        lv_total = lv_total + member-zppar.
      ENDLOOP.

      IF lv_total <> 100 AND lv_total <> 0.
        LOOP AT members INTO member WHERE zcdaz = period_key-zcdaz AND erdat = period_key-erdat
                                      AND zdtin = period_key-zdtin AND zdtfi = period_key-zdtfi.
          APPEND VALUE #(
            %tky = member-%tky
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Shareholding for period { period_key-zdtin } - { period_key-zdtfi } must equal 100% (current: { lv_total }%)| )
            %element-zppar = if_abap_behv=>mk-on
          ) TO reported-zprsc.
          APPEND VALUE #( %tky = member-%tky ) TO failed-zprsc.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
