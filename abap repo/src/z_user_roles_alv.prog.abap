*&---------------------------------------------------------------------*
*& Report  ZUSER_ROLES_ALV
*& Description: Display all active users with their assigned roles
*&---------------------------------------------------------------------*
REPORT zuser_roles_alv.

TABLES: usr02, agr_users.
*----------------------------------------------------------------------*
* Type definitions
*----------------------------------------------------------------------*
TYPES:
  BEGIN OF ty_user_roles,
    bname     TYPE usr02-bname,      " User Name
    ustyp     TYPE usr02-ustyp,      " User Type
    class     TYPE usr02-class,      " User Group
    gltgb     TYPE usr02-gltgb,      " Validity End Date
    trdat     TYPE usr02-trdat,      " Last Logon Date
    agr_name  TYPE agr_users-agr_name, " Role Name
    from_dat  TYPE agr_users-from_dat, " Role Valid From
    to_dat    TYPE agr_users-to_dat,   " Role Valid To
    org_flag  TYPE agr_users-org_flag, " Org. Management Flag
  END OF ty_user_roles.

*----------------------------------------------------------------------*
* Data declarations
*----------------------------------------------------------------------*
DATA:
  gt_user_roles TYPE STANDARD TABLE OF ty_user_roles,
  go_alv        TYPE REF TO cl_salv_table,
  go_columns    TYPE REF TO cl_salv_columns_table,
  go_column     TYPE REF TO cl_salv_column_table,
  go_functions  TYPE REF TO cl_salv_functions_list,
  go_display    TYPE REF TO cl_salv_display_settings,
  go_sorts      TYPE REF TO cl_salv_sorts,
  go_ex         TYPE REF TO cx_salv_error.

*----------------------------------------------------------------------*
* Selection Screen
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  SELECT-OPTIONS: so_bname FOR usr02-bname,       " User Name
                  so_class FOR usr02-class,        " User Group
                  so_role  FOR agr_users-agr_name. " Role Name
  PARAMETERS:     p_ldate  AS CHECKBOX DEFAULT 'X'. " Only Valid Roles
SELECTION-SCREEN END OF BLOCK b1.

*----------------------------------------------------------------------*
* Start-of-Selection
*----------------------------------------------------------------------*
START-OF-SELECTION.
  PERFORM fetch_data.
  PERFORM display_alv.

*----------------------------------------------------------------------*
* Form: Fetch Data
*----------------------------------------------------------------------*
FORM fetch_data.

  DATA: lv_today TYPE sy-datum.
  lv_today = sy-datum.

  " Join USR02 (active users) with AGR_USERS (role assignments)
  " USR02-USTYP filters valid user types; exclude locked users (UFLAG = 0)
  " AGR_USERS contains the role-to-user assignments
  SELECT u~bname,
         u~ustyp,
         u~class,
         u~gltgb,
         u~trdat,
         r~agr_name,
         r~from_dat,
         r~to_dat,
         r~org_flag
    FROM usr02 AS u
    INNER JOIN agr_users AS r
      ON r~uname = u~bname
    WHERE u~bname   IN @so_bname
      AND u~class   IN @so_class
      AND r~agr_name IN @so_role
      AND u~gltgb   >= @lv_today    " User account not expired
      AND u~uflag   = 0             " User not locked
      AND ( @p_ldate = ' '
            OR ( r~from_dat <= @lv_today
                 AND r~to_dat >= @lv_today ) ) " Only currently valid roles
    ORDER BY u~bname, r~agr_name
    INTO CORRESPONDING FIELDS OF TABLE @gt_user_roles.

  IF sy-subrc <> 0 OR lines( gt_user_roles ) = 0.
    MESSAGE 'No active users with assigned roles found.' TYPE 'I'.
  ENDIF.

ENDFORM.

*----------------------------------------------------------------------*
* Form: Display ALV
*----------------------------------------------------------------------*
FORM display_alv.

  IF gt_user_roles IS INITIAL.
    RETURN.
  ENDIF.

  " Create ALV instance
  TRY.
      cl_salv_table=>factory(
        IMPORTING
          r_salv_table = go_alv
        CHANGING
          t_table      = gt_user_roles ).

    CATCH cx_salv_msg INTO go_ex.
      MESSAGE go_ex->get_text( ) TYPE 'E'.
      RETURN.
  ENDTRY.

  "----- Functions (toolbar buttons) -----
  go_functions = go_alv->get_functions( ).
  go_functions->set_all( abap_true ).     " Enable all standard buttons

  "----- Display Settings -----
  go_display = go_alv->get_display_settings( ).
  go_display->set_list_header( 'Active Users and Assigned Roles' ).
  go_display->set_striped_pattern( abap_true ).

  "----- Column Settings -----
  go_columns = go_alv->get_columns( ).
  go_columns->set_optimize( abap_true ).  " Auto-fit column widths

  TRY.
      " User Name
      go_column ?= go_columns->get_column( 'BNAME' ).
      go_column->set_short_text( 'User' ).
      go_column->set_medium_text( 'User Name' ).
      go_column->set_long_text( 'User Name' ).

      " User Type
      go_column ?= go_columns->get_column( 'USTYP' ).
      go_column->set_short_text( 'Type' ).
      go_column->set_medium_text( 'User Type' ).
      go_column->set_long_text( 'User Type' ).

      " User Group
      go_column ?= go_columns->get_column( 'CLASS' ).
      go_column->set_short_text( 'Group' ).
      go_column->set_medium_text( 'User Group' ).
      go_column->set_long_text( 'User Group' ).

      " Validity End Date
      go_column ?= go_columns->get_column( 'GLTGB' ).
      go_column->set_short_text( 'Valid To' ).
      go_column->set_medium_text( 'Valid To Date' ).
      go_column->set_long_text( 'Account Valid To' ).

      " Last Logon Date
      go_column ?= go_columns->get_column( 'TRDAT' ).
      go_column->set_short_text( 'Last Logon' ).
      go_column->set_medium_text( 'Last Logon' ).
      go_column->set_long_text( 'Last Logon Date' ).

      " Role Name
      go_column ?= go_columns->get_column( 'AGR_NAME' ).
      go_column->set_short_text( 'Role' ).
      go_column->set_medium_text( 'Role Name' ).
      go_column->set_long_text( 'Assigned Role' ).

      " Role Valid From
      go_column ?= go_columns->get_column( 'FROM_DAT' ).
      go_column->set_short_text( 'From' ).
      go_column->set_medium_text( 'Role From' ).
      go_column->set_long_text( 'Role Valid From' ).

      " Role Valid To
      go_column ?= go_columns->get_column( 'TO_DAT' ).
      go_column->set_short_text( 'To' ).
      go_column->set_medium_text( 'Role To' ).
      go_column->set_long_text( 'Role Valid To' ).

      " Org. Flag
      go_column ?= go_columns->get_column( 'ORG_FLAG' ).
      go_column->set_short_text( 'Org Mgmt' ).
      go_column->set_medium_text( 'Org. Flag' ).
      go_column->set_long_text( 'Org. Management' ).

    CATCH cx_salv_not_found.
      " Column not found - continue gracefully
  ENDTRY.

  "----- Sorting -----
  go_sorts = go_alv->get_sorts( ).
  TRY.
      go_sorts->add_sort( 'BNAME' ).
      go_sorts->add_sort( 'AGR_NAME' ).
    CATCH cx_salv_not_found
          cx_salv_existing
          cx_salv_data_error.
      " Ignore sort errors
  ENDTRY.

  "----- Display -----
  go_alv->display( ).

ENDFORM.
