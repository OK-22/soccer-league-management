*&---------------------------------------------------------------------*
*& Class: ZCL_LEAGUE_MANAGER
*& Description: Main class for Soccer League Management System
*& Handles team registration, match recording, and standings calculation
*&---------------------------------------------------------------------*

CLASS zcl_league_manager DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_team,
        team_id   TYPE char10,
        team_name TYPE char50,
        city      TYPE char30,
        founded   TYPE i,
      END OF ty_team,

      BEGIN OF ty_match_result,
        match_id    TYPE char12,
        home_team   TYPE char10,
        away_team   TYPE char10,
        home_goals  TYPE i,
        away_goals  TYPE i,
        match_date  TYPE datum,
      END OF ty_match_result,

      BEGIN OF ty_standing,
        team_id  TYPE char10,
        played   TYPE i,
        won      TYPE i,
        drawn    TYPE i,
        lost     TYPE i,
        gf       TYPE i,   " Goals for
        ga       TYPE i,   " Goals against
        gd       TYPE i,   " Goal difference
        points   TYPE i,
      END OF ty_standing,

      tt_teams     TYPE TABLE OF ty_team,
      tt_results   TYPE TABLE OF ty_match_result,
      tt_standings TYPE TABLE OF ty_standing.

    METHODS:
      constructor,
      register_team
        IMPORTING is_team TYPE ty_team
        RETURNING VALUE(rv_success) TYPE abap_bool,
      record_result
        IMPORTING is_result TYPE ty_match_result
        RETURNING VALUE(rv_success) TYPE abap_bool,
      calculate_standings
        RETURNING VALUE(rt_standings) TYPE tt_standings,
      get_top_scorers
        RETURNING VALUE(rt_teams) TYPE tt_teams,
      display_league_table.

  PRIVATE SECTION.
    DATA: mt_teams   TYPE tt_teams,
          mt_results TYPE tt_results.

    METHODS:
      find_team
        IMPORTING iv_team_id       TYPE char10
        RETURNING VALUE(rs_team)   TYPE ty_team,
      get_points_for_result
        IMPORTING iv_home_goals    TYPE i
                  iv_away_goals    TYPE i
        EXPORTING ev_home_points   TYPE i
                  ev_away_points   TYPE i.

ENDCLASS.


CLASS zcl_league_manager IMPLEMENTATION.

  METHOD constructor.
    CLEAR: mt_teams, mt_results.
  ENDMETHOD.

  METHOD register_team.
    " Check for duplicate team ID
    READ TABLE mt_teams WITH KEY team_id = is_team-team_id TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      rv_success = abap_false.
      RETURN.
    ENDIF.
    APPEND is_team TO mt_teams.
    rv_success = abap_true.
  ENDMETHOD.

  METHOD record_result.
    " Validate both teams exist
    DATA(ls_home) = find_team( is_result-home_team ).
    DATA(ls_away) = find_team( is_result-away_team ).
    IF ls_home-team_id IS INITIAL OR ls_away-team_id IS INITIAL.
      rv_success = abap_false.
      RETURN.
    ENDIF.
    APPEND is_result TO mt_results.
    rv_success = abap_true.
  ENDMETHOD.

  METHOD calculate_standings.
    DATA: lt_standings TYPE tt_standings,
          ls_standing  TYPE ty_standing.

    " Initialize standings for all teams
    LOOP AT mt_teams INTO DATA(ls_team).
      CLEAR ls_standing.
      ls_standing-team_id = ls_team-team_id.
      APPEND ls_standing TO lt_standings.
    ENDLOOP.

    " Process each match result
    LOOP AT mt_results INTO DATA(ls_result).
      DATA(lv_home_pts) = 0.
      DATA(lv_away_pts) = 0.
      get_points_for_result(
        EXPORTING iv_home_goals  = ls_result-home_goals
                  iv_away_goals  = ls_result-away_goals
        IMPORTING ev_home_points = lv_home_pts
                  ev_away_points = lv_away_pts ).

      " Update home team
      READ TABLE lt_standings WITH KEY team_id = ls_result-home_team
                                       ASSIGNING FIELD-SYMBOL(<fs_home>).
      IF sy-subrc = 0.
        <fs_home>-played += 1.
        <fs_home>-gf     += ls_result-home_goals.
        <fs_home>-ga     += ls_result-away_goals.
        <fs_home>-gd      = <fs_home>-gf - <fs_home>-ga.
        <fs_home>-points += lv_home_pts.
        IF lv_home_pts = 3. <fs_home>-won  += 1.
        ELSEIF lv_home_pts = 1. <fs_home>-drawn += 1.
        ELSE. <fs_home>-lost += 1. ENDIF.
      ENDIF.

      " Update away team
      READ TABLE lt_standings WITH KEY team_id = ls_result-away_team
                                       ASSIGNING FIELD-SYMBOL(<fs_away>).
      IF sy-subrc = 0.
        <fs_away>-played += 1.
        <fs_away>-gf     += ls_result-away_goals.
        <fs_away>-ga     += ls_result-home_goals.
        <fs_away>-gd      = <fs_away>-gf - <fs_away>-ga.
        <fs_away>-points += lv_away_pts.
        IF lv_away_pts = 3. <fs_away>-won  += 1.
        ELSEIF lv_away_pts = 1. <fs_away>-drawn += 1.
        ELSE. <fs_away>-lost += 1. ENDIF.
      ENDIF.
    ENDLOOP.

    " Sort by points desc, then goal difference desc
    SORT lt_standings BY points DESCENDING gd DESCENDING gf DESCENDING.
    rt_standings = lt_standings.
  ENDMETHOD.

  METHOD display_league_table.
    DATA(lt_standings) = calculate_standings( ).
    WRITE: / '--- LEAGUE TABLE ---'.
    WRITE: / |{'Team'(10)} {'P':>3} {'W':>3} {'D':>3} {'L':>3} {'GD':>4} {'Pts':>4}|.
    LOOP AT lt_standings INTO DATA(ls_row).
      WRITE: / |{ls_row-team_id(10)} {ls_row-played:>3} {ls_row-won:>3} {ls_row-drawn:>3} {ls_row-lost:>3} {ls_row-gd:>4} {ls_row-points:>4}|.
    ENDLOOP.
  ENDMETHOD.

  METHOD find_team.
    READ TABLE mt_teams INTO rs_team WITH KEY team_id = iv_team_id.
  ENDMETHOD.

  METHOD get_points_for_result.
    IF iv_home_goals > iv_away_goals.
      ev_home_points = 3. ev_away_points = 0.
    ELSEIF iv_home_goals = iv_away_goals.
      ev_home_points = 1. ev_away_points = 1.
    ELSE.
      ev_home_points = 0. ev_away_points = 3.
    ENDIF.
  ENDMETHOD.

  METHOD get_top_scorers.
    rt_teams = mt_teams.
  ENDMETHOD.

ENDCLASS.
