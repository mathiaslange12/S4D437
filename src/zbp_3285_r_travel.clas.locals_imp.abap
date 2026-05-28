CLASS lsc_z3285_r_travel DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_z3285_r_travel IMPLEMENTATION.
  METHOD save_modified.
    IF create-travel IS NOT INITIAL.
      RAISE ENTITY EVENT z3285_r_travel~TravelCreated
            FROM VALUE #( FOR <new_travel> IN create-travel
                          ( AgencyId = <new_travel>-AgencyId
                            TravelId = <new_travel>-TravelId
                            origin   = 'Z3285_R_TRAVEL' ) ).
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS validateFlightDate FOR VALIDATE ON SAVE
      IMPORTING keys FOR Item~validateFlightDate.
    METHODS determineTravelDates FOR DETERMINE ON SAVE
      IMPORTING keys FOR Item~determineTravelDates.

ENDCLASS.

CLASS lhc_item IMPLEMENTATION.
  METHOD validateFlightDate.
    CONSTANTS c_area TYPE string VALUE `FLIGHTDATE`.

    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
         ENTITY Item
         FIELDS ( AgencyId TravelId FlightDate )
         WITH CORRESPONDING #( keys )
         RESULT DATA(items).

    LOOP AT items ASSIGNING FIELD-SYMBOL(<item>).
      APPEND VALUE #( %tky        = <item>-%tky
                      %state_area = c_area )
             TO reported-item.

      IF <item>-FlightDate IS INITIAL.
        APPEND VALUE #( %tky = <item>-%tky ) TO failed-item.

        APPEND VALUE #( %tky                = <item>-%tky
                        %msg                = NEW /lrn/cm_s4d437( textid   = /lrn/cm_s4d437=>field_empty
                                                                  severity = if_abap_behv_message=>severity-error )
                        %element-FlightDate = if_abap_behv=>mk-on
                        %state_area         = c_area
                        %path-travel        = CORRESPONDING #( <item> ) )
               TO reported-item.
      ELSEIF <item>-FlightDate < cl_abap_context_info=>get_system_date( ).
        APPEND VALUE #( %tky = <item>-%tky ) TO failed-item.

        APPEND VALUE #( %tky                = <item>-%tky
                        %msg                = NEW /lrn/cm_s4d437( textid   = /lrn/cm_s4d437=>flight_date_past
                                                                  severity = if_abap_behv_message=>severity-error )
                        %element-FlightDate = if_abap_behv=>mk-on
                        %state_area         = c_area
                        %path-travel        = CORRESPONDING #( <item> ) )
               TO reported-item.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD determineTravelDates.
    READ ENTITIES OF Z3285_R_Travel IN LOCAL MODE
         ENTITY Item
         FIELDS ( FlightDate )
         WITH CORRESPONDING #( keys )
         RESULT DATA(items)

         BY \_Travel
         FIELDS ( BeginDate EndDate )
         WITH CORRESPONDING #( keys )
         RESULT DATA(travels)
         LINK DATA(link).

    LOOP AT items ASSIGNING FIELD-SYMBOL(<item>).
      ASSIGN travels[ KEY id
                      %tky = link[ KEY id
                                   source-%tky = <item>-%tky ]-target-%tky ] TO FIELD-SYMBOL(<travel>).

      IF <travel>-EndDate < <item>-FlightDate.
        <travel>-EndDate = <item>-FlightDate.
      ENDIF.
      IF     <item>-FlightDate > cl_abap_context_info=>get_system_date( )
         AND <item>-FlightDate < <travel>-BeginDate.
        <travel>-BeginDate = <item>-FlightDate.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF Z3285_R_Travel IN LOCAL MODE
           ENTITY Travel
           UPDATE
           FIELDS ( BeginDate EndDate )
           WITH CORRESPONDING #( travels ).
  ENDMETHOD.

ENDCLASS.

CLASS lhc_travel DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Travel RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Travel RESULT result.
    METHODS cancel_travel FOR MODIFY
      IMPORTING keys FOR ACTION Travel~cancel_travel.
    METHODS validateDescription FOR VALIDATE ON SAVE
      IMPORTING keys FOR Travel~validateDescription.
    METHODS determineStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Travel~determineStatus.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Travel RESULT result.
    METHODS validatecustomer FOR VALIDATE ON SAVE
      IMPORTING keys FOR travel~validatecustomer.
    METHODS determineduration FOR DETERMINE ON SAVE
      IMPORTING keys FOR travel~determineduration.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE Travel.

ENDCLASS.

CLASS lhc_travel IMPLEMENTATION.
  METHOD get_instance_authorizations.
*    result = CORRESPONDING #( keys ).
*
*    LOOP AT result ASSIGNING FIELD-SYMBOL(<result>).
*      DATA(rc) = /lrn/cl_s4d437_model=>authority_check( i_agencyid = <result>-AgencyId
*                                                        i_actvt    = '02' ).
*      IF rc <> 0.
*        <result>-%action-cancel_travel = if_abap_behv=>auth-unauthorized.
*        <result>-%update = if_abap_behv=>auth-unauthorized.
*      ELSE.
*        <result>-%action-cancel_travel = if_abap_behv=>auth-allowed.
*        <result>-%update = if_abap_behv=>auth-allowed.
*      ENDIF.
*    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD cancel_travel.

    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
      ENTITY Travel
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(travels).

    LOOP AT travels ASSIGNING FIELD-SYMBOL(<travel>).
      IF <travel>-status <> 'C'.
        MODIFY ENTITIES OF z3285_r_travel IN LOCAL MODE
          ENTITY travel
            UPDATE
              FIELDS ( status )
              WITH VALUE #( ( %tky = <travel>-%tky
                              status = 'C'
                            ) )
              FAILED failed
              REPORTED reported.

      ELSE.
        APPEND VALUE #( %tky = <travel>-%tky ) TO failed-travel.

        APPEND VALUE #( %tky = <travel>-%tky
                        %msg = NEW zcm_3285_travel( textid = zcm_3285_travel=>already_canceled
                                                    severity = if_abap_behv_message=>severity-error ) )
                      TO reported-travel.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateDescription.

    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
      ENTITY Travel
        FIELDS ( description )
        WITH CORRESPONDING #( keys )
        RESULT DATA(travels).

    LOOP AT travels ASSIGNING FIELD-SYMBOL(<travel>).
      IF <travel>-Description IS INITIAL.
        APPEND VALUE #( %tky = <travel>-%tky ) TO failed-travel.

        APPEND VALUE #( %tky = <travel>-%tky
                        %msg = NEW zcm_3285_travel( textid = zcm_3285_travel=>no_description
                                                    severity = if_abap_behv_message=>severity-error )
                        %element-description = if_abap_behv=>mk-on )
                      TO reported-travel.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_create.
    DATA(agencyid) = /lrn/cl_s4d437_model=>get_agency_by_user( ).

    mapped-travel = CORRESPONDING #( entities ).

    LOOP AT mapped-travel ASSIGNING FIELD-SYMBOL(<mapping>).
      <mapping>-AgencyId = agencyid.
      <mapping>-TravelId = /lrn/cl_s4d437_model=>get_next_travelid( ).
    ENDLOOP.

  ENDMETHOD.

  METHOD determineStatus.

    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
        ENTITY Travel
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
        RESULT DATA(travels).

    DELETE travels WHERE Status IS NOT INITIAL.
    CHECK travels IS NOT INITIAL.

    MODIFY ENTITIES OF z3285_r_travel IN LOCAL MODE
      ENTITY Travel
        UPDATE
          FIELDS ( status )
          WITH VALUE #( FOR travel IN travels ( %tky = travel-%tky
                                                status = 'N' ) )
          REPORTED DATA(update_reported).

    reported = CORRESPONDING #( DEEP update_reported ).

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
      ENTITY Travel
        FIELDS ( BeginDate EndDate )
        WITH CORRESPONDING #( keys )
        RESULT DATA(travels).

    result = VALUE #( FOR travel IN travels
                       ( %tky = travel-%tky
                         %field-BeginDate = COND #( WHEN travel-BeginDate < cl_abap_context_info=>get_system_date( )
                                                          THEN if_abap_behv=>fc-f-read_only
                                                          ELSE if_abap_behv=>fc-f-mandatory )
                         %field-EndDate = COND #( WHEN travel-EndDate < cl_abap_context_info=>get_system_date( )
                                                          THEN if_abap_behv=>fc-f-read_only
                                                          ELSE if_abap_behv=>fc-f-mandatory )
                         %action-cancel_travel = COND #( WHEN travel-BeginDate < cl_abap_context_info=>get_system_date( )
                                                          THEN if_abap_behv=>fc-o-disabled
                                                          ELSE if_abap_behv=>fc-o-enabled )
                                                          ) ).
  ENDMETHOD.

  METHOD validateCustomer.
    CONSTANTS c_area TYPE string VALUE `CUST`.

    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
      ENTITY travel
      FIELDS ( customerid )
      WITH CORRESPONDING #( keys )
      RESULT DATA(travels).

    LOOP AT travels ASSIGNING FIELD-SYMBOL(<travel>).

      APPEND VALUE #( %tky = <travel>-%tky
                      %state_area = c_area
                     )
          TO reported-travel.

      IF <travel>-customerid IS INITIAL.

        APPEND VALUE #(  %tky = <travel>-%tky )
            TO failed-travel.

        APPEND VALUE #( %tky = <travel>-%tky
                        %msg = NEW /lrn/cm_s4d437(
                                     /lrn/cm_s4d437=>field_empty
                                   )
                        %element-customerid = if_abap_behv=>mk-on
                        %state_area = c_area
                       )
            TO reported-travel.
      ELSE.

        SELECT SINGLE
          FROM /dmo/i_customer
        FIELDS customerid
         WHERE customerid = @<travel>-customerid
          INTO @DATA(dummy).

        IF sy-subrc <> 0.

          APPEND VALUE #(  %tky = <travel>-%tky )
              TO failed-travel.

          APPEND VALUE #( %tky = <travel>-%tky
                          %msg = NEW /lrn/cm_s4d437(
                                       textid     = /lrn/cm_s4d437=>customer_not_exist
                                       customerid = <travel>-customerid
                                     )
                          %element-customerid = if_abap_behv=>mk-on
                          %state_area = c_area
                         )
          TO reported-travel.

        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD determineDuration.
    READ ENTITIES OF z3285_r_travel IN LOCAL MODE
        ENTITY Travel
        FIELDS ( BeginDate EndDate )
        WITH CORRESPONDING #( keys )
        RESULT DATA(travels).

    LOOP AT travels ASSIGNING FIELD-SYMBOL(<travel>).
      <travel>-Duration = <travel>-EndDate - <travel>-BeginDate.
    ENDLOOP.

    MODIFY ENTITIES OF z3285_r_travel IN LOCAL MODE
      ENTITY Travel
        UPDATE
          FIELDS ( duration )
          WITH CORRESPONDING #( travels ).

  ENDMETHOD.

ENDCLASS.
