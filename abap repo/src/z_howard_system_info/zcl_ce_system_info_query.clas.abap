CLASS zcl_ce_system_info_query DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PRIVATE SECTION.
    TYPES: BEGIN OF ty_system_info,
             system_id        TYPE sysysid,
             sap_release      TYPE sysaprl,
             host_name        TYPE syhost,
             fqhn             TYPE string,
             db_system        TYPE sydbsys,
             db_host          TYPE rfcdbhost,
             db_name          TYPE sysysid,
             operating_system TYPE syopsys,
             kernel_release   TYPE sykernrl,
             ip_address       TYPE rfcipaddr,
             ip_address_v6    TYPE rfcipv6addr,
             rfc_destination  TYPE rfcdest,
             is_s4hana        TYPE abap_boolean,
           END OF ty_system_info.

    TYPES ty_system_info_list TYPE STANDARD TABLE OF ty_system_info WITH EMPTY KEY.

    "! Calls RFC_SYSTEM_INFO and maps the result into a typed structure.
    METHODS read_system_info
      RETURNING VALUE(result) TYPE ty_system_info
      RAISING   cx_rap_query_provider.

ENDCLASS.


CLASS zcl_ce_system_info_query IMPLEMENTATION.

  METHOD if_rap_query_provider~select.
    TRY.

        FINAL(top) = io_request->get_paging( )->get_page_size( ).
        FINAL(skip) = io_request->get_paging( )->get_offset( ).
        DATA(max_rows) = COND #( WHEN top = if_rap_query_paging=>page_size_unlimited THEN 0 ELSE top ).

        DATA(system_info) = read_system_info( ).

        DATA(result_table) = VALUE ty_system_info_list( ( system_info ) ).

        IF io_request->is_data_requested( ).
          io_response->set_data( result_table ).
        ENDIF.

        IF io_request->is_total_numb_of_rec_requested( ).
          io_response->set_total_number_of_records( lines( result_table ) ).
        ENDIF.

      CATCH cx_rap_query_provider INTO DATA(query_error).
        RAISE EXCEPTION query_error.
      CATCH cx_root INTO DATA(unexpected_error).
        DATA(error_message) = unexpected_error->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD read_system_info.
    DATA rfc_system_info TYPE rfcsi.
    DATA s4hana_flag     TYPE char1.
    DATA fqhn_value      TYPE string.

    CALL FUNCTION 'RFC_SYSTEM_INFO'
      IMPORTING rfcsi_export = rfc_system_info
                s4_hana      = s4hana_flag
                fqhn         = fqhn_value.

    " Read the fully-qualified hostname directly — the same way
    " RFC_SYSTEM_INFO does it internally when called via RFC.
    cl_spfl_profile_parameter=>get_value( EXPORTING name  = 'SAPLOCALHOSTFULL'
                                          IMPORTING value = fqhn_value ).

    result = VALUE #( system_id        = rfc_system_info-rfcsysid
                      sap_release      = rfc_system_info-rfcsaprl
*                      host_name        = rfc_system_info-rfchost2
*                      fqhn             = fqhn_value
                      db_system        = rfc_system_info-rfcdbsys
*                      db_host          = rfc_system_info-rfcdbhost
*                      db_name          = rfc_system_info-rfcdatabs
                      operating_system = rfc_system_info-rfcopsys
                      kernel_release   = rfc_system_info-rfckernrl
*                      ip_address       = rfc_system_info-rfcipaddr
*                      ip_address_v6    = rfc_system_info-rfcipv6addr
*                      rfc_destination  = rfc_system_info-rfcdest
                      is_s4hana        = xsdbool( cl_cos_utilities=>is_s4h( ) ) ).
  ENDMETHOD.

ENDCLASS.
