C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM: TG_TO_LL         THICKENS A GLOBAL THINNED GRID
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: Converts a global thinned grid into a regular
C           lat/long grid using a cubic interpolation.
C
C PROGRAM HISTORY LOG:
C   93-02-04  R. BALE      - Originator (UK Met Office)
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL TG_TO_LL(IINROW,IINPNTS,
C         &               IOUTROW,IOUTCOL,
C         &               IWRKROW,IWRKCOL,RWORK)
C   INPUT ARGUMENT LIST:
C     IINROW   - I*4 , No. of rows  in input grid
C     IINPNTS  - I*4 , No. of points in each row of input grid
C     IOUTROW  - I*4 , No. of rows in output grid
C     IOUTCOL  - I*4 , No. of columns in output grid
C     IWRKROW  - I*4 , No. of rows in workspace
C     IWRKCOL  - I*4 , No. of columns in workspace
C   OUTPUT ARGUMENT LIST:
C     RWORK    - REAL, Workspace
C
C   SUBPROGRAMS CALLED:
C    LIBRARY:
C      UNIQUE: - INTCOLS, INTROWS
C      W3LIB : - NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
      SUBROUTINE TG_TO_LL(IINROW,IINPNTS,
     &                    IOUTROW,IOUTCOL,
     &                    IWRKROW,IWRKCOL,RWORK)
C
      IMPLICIT NONE
C*****  Argument list  *************************************************
C IN
      INTEGER
     &    IINROW,    ! Number of rows in input grid
     &    IINPNTS(IINROW) ! No. of points in each row of input grid
      INTEGER
     &    IOUTROW,   ! Number of rows in output grid
     &    IOUTCOL    ! Number of columns in output grid
C IN
      INTEGER
     &    IWRKROW,   ! Number of rows in workspace
     &    IWRKCOL    ! Number of columns in workspace
C WORKSPACE
      REAL
     &    RWORK(0:IWRKROW,IWRKCOL)  ! Workspace
C***********************************************************************
C*****  The subroutine starts here  ************************************
C     BEGIN
C*****  Interpolate in the east/west direction  ************************
        CALL INTROWS(IINROW,IINPNTS,IOUTCOL,
     &               IWRKROW,IWRKCOL,RWORK)
C***********************************************************************
C*****  Interpolate in the north/south direction  **********************
        CALL INTCOLS(IINROW,IOUTCOL,IOUTROW,
     &               IWRKROW,IWRKCOL,RWORK)
C***********************************************************************
      RETURN
      END
