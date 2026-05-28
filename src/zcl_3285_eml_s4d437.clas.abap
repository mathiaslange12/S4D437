CLASS zcl_3285_eml_s4d437 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .

    CONSTANTS c_agency_id TYPE /dmo/agency_id VALUE '070050'.
    CONSTANTS c_travel_id TYPE /dmo/travel_id VALUE '00007005'.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_3285_eml_s4d437 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.

    READ ENTITIES OF z3285_r_travel
         ENTITY Travel
         ALL FIELDS WITH
         VALUE #( ( AgencyId = c_agency_id
                    TravelId = c_travel_id ) )
         RESULT DATA(travels)
         FAILED DATA(failed).

    IF failed IS NOT INITIAL.
      out->write( 'Error retrieving the travel' ).
    ENDIF.

    MODIFY ENTITIES OF z3285_r_travel
        ENTITY Travel
           UPDATE FIELDS ( Description )
           WITH VALUE #( ( %key-AgencyId = c_agency_id
                           %key-TravelId = c_travel_id
                           Description = 'My new Travel Description' ) )
           FAILED failed.

    IF failed IS NOT INITIAL.
      ROLLBACK ENTITIES.
      out->write( 'Error updating the travel' ).
    ELSE.
      out->write( 'Description successfully updated' ).
      COMMIT ENTITIES.
    ENDIF.

  ENDMETHOD.
ENDCLASS.
