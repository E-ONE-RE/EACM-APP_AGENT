CLASS lhc_/eacm/i_zprcn DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR /eacm/iZprcn
        RESULT result.
    METHODS:
      validateContractDates FOR VALIDATE ON SAVE
        IMPORTING keys FOR /eacm/iZprcn~validateContractDates,
      clearZdtconf FOR DETERMINE ON MODIFY
       keys FOR /eacm/iZprcn~clearZdtconf.
ENDCLASS.

CLASS lhc_/eacm/i_zprcn IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD validateContractDates.
    READ ENTITIES OF /eacm/i_zprcn IN LOCAL MODE
      ENTITY /eacm/iZprcn
        FIELDS ( Zcdaz Bukrs Zcdco Zdtin Zdtfi Zstre )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_contracts).

    LOOP AT lt_contracts INTO DATA(ls_contract).
      APPEND VALUE #(
        %tky        = ls_contract-%tky
        %state_area = 'VALIDATE_DATES'
      ) TO reported-/eacm/iZprcn.

      IF ls_contract-Zdtin IS INITIAL OR ls_contract-Zdtfi IS INITIAL.
        CONTINUE.
      ENDIF.

      IF ls_contract-Zdtfi < ls_contract-Zdtin.
        APPEND VALUE #(
          %tky = ls_contract-%tky
        ) TO failed-/eacm/iZprcn.

        APPEND VALUE #(
          %tky                 = ls_contract-%tky
          %state_area          = 'VALIDATE_DATES'
          %element-Zdtin       = if_abap_behv=>mk-on
          %element-Zdtfi       = if_abap_behv=>mk-on
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = |End date ({ ls_contract-Zdtfi DATE = USER }) must be greater than or equal to start date ({ ls_contract-Zdtin DATE = USER })| )
        ) TO reported-/eacm/iZprcn.
        CONTINUE.
      ENDIF.

      SELECT SINGLE zcdco, zdtin, zdtfi FROM /eacm/prcn
        WHERE zcdaz = @ls_contract-Zcdaz
          AND bukrs = @ls_contract-Bukrs
          AND zcdco <> @ls_contract-Zcdco
          AND zdtin <= @ls_contract-Zdtfi
          AND zdtfi >= @ls_contract-Zdtin
          AND zstre <> 'A'
        INTO @DATA(ls_overlap).

      IF sy-subrc = 0.
        DATA(lv_msg) = |Date range overlaps with contract { ls_overlap-zcdco } ({ ls_overlap-zdtin DATE = USER } - { ls_overlap-zdtfi DATE = USER })|.

        APPEND VALUE #(
          %tky = ls_contract-%tky
        ) TO failed-/eacm/iZprcn.

        APPEND VALUE #(
          %tky                 = ls_contract-%tky
          %state_area          = 'VALIDATE_DATES'
          %element-Zdtin       = if_abap_behv=>mk-on
          %element-Zdtfi       = if_abap_behv=>mk-on
          %msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = lv_msg )
        ) TO reported-/eacm/iZprcn.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD clearZdtconf.

    READ ENTITIES OF /eacm/i_zprcn IN LOCAL MODE
      ENTITY /eacm/iZprcn
        FIELDS ( Zdatamin )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_data).

    MODIFY ENTITIES OF /eacm/i_zprcn IN LOCAL MODE
      ENTITY /eacm/iZprcn
        UPDATE FIELDS ( Zdtconf )
        WITH VALUE #(
          FOR row IN lt_data
          WHERE ( Zdatamin IS NOT INITIAL )
          (
            %tky    = row-%tky
            Zdtconf = VALUE #( )
          )
        ).

  ENDMETHOD.

ENDCLASS.
