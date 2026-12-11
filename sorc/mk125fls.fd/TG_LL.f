C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM: TG-LL          THICKENS GLOBAL THINNED GRIDS TO REG. GRD
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: To convert a global thinned grid into a regular
C           lat/long grid using a cubic interpolation.
C           Not really suitable for u and v fields. (See TG_LL_UV)
C
C PROGRAM HISTORY LOG:
C   93-02-16  R. BALE      - Originator
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL TG_LL   (IINROW,IINPNTS,ISIZEIN,RTGDATA,
C         &               IOUTROW,IOUTCOL,ISIZOUT,IWRKROW,IWRKCOL,
C         &               RLLDATA,RWORK,IRC)
C   INPUT ARGUMENT LIST:
C     IINROW   - I*4 , No. of rows  in input grid
C     IINPNTS  - I*4 , No. of points in each row of input grid
C     ISIZEIN  - I*4 , Size of input array
C     RTGDATA  - REAL, Output data
C     IOUTROW  - I*4 , No. of rows in output grid
C     IOUTCOL  - I*4 , No. of columns in output grid
C     ISIZOUT  - I*4 , Size of output array
C     IWRKROW  - I*4 , No. of rows in workspace
C     IWRKCOL  - I*4 , No. of columns in workspace
C   OUTPUT ARGUMENT LIST:
C     RLLDATA  - REAL, Array of output data
C     RWORK    - REAL, Workspace
C     IRC      - I*4 , Return code
C
C   SUBPROGRAMS CALLED:
C    LIBRARY:
C      UNIQUE: - TG_TO_LL
C      W3LIB : - NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
      SUBROUTINE TG_LL   (IINROW,IINPNTS,ISIZEIN,RTGDATA,
     &                    IOUTROW,IOUTCOL,ISIZOUT,IWRKROW,IWRKCOL,
     &                    RLLDATA,RWORK,IRC)
C
      IMPLICIT NONE
										
C*****  Argument list  *************************************************
C IN
      INTEGER
     &    IINROW,    ! Number of rows in input grid
     &    IINPNTS(IINROW),     ! No. of points in each row of input grid
     &    ISIZEIN    ! Size of input array
      REAL
     &    RTGDATA(ISIZEIN) ! Array of output data
      INTEGER
     &    IOUTROW,   ! Number of rows in output grid
     &    IOUTCOL,   ! Number of columns in output grid
     &    ISIZOUT    ! Size of output array
C IN
      INTEGER
     &    IWRKROW,   ! Number of rows in workspace
     &    IWRKCOL    ! Number of columns in workspace
C OUT
      REAL
     &    RLLDATA(ISIZOUT)  ! Array of output data
C WORKSPACE
      REAL
     &    RWORK(0:IWRKROW,IWRKCOL)  ! Workspace
C RETURN CODE
      INTEGER
     &    IRC   ! Return code, 0=success, 1=incorrect array bounds
C***********************************************************************
C*****  Other variables used  ******************************************
      INTEGER
     &    ICOUNT,
     &    IA,IB,IC,ID,IE,IF    ! Loop counters
C***********************************************************************
C*****  The subroutine starts here  ************************************
C     BEGIN
C*****  Check the grid sizes  ******************************************
      IRC=0
      IF ((IINROW.LT.3).OR.(IINROW.GT.500))   IRC=1
cc      print *,'rg_ll check point 1 = ',IRC
      IF ((IOUTROW.LT.2).OR.(IOUTROW.GT.500)) IRC=1
cc      print *,'rg_ll check point 2 = ',IRC
      IF ((IOUTCOL.LT.2).OR.(IOUTCOL.GT.500)) IRC=1
cc      print *,'rg_ll check point 3 = ',IRC
      IF ((IWRKROW.LT.IINROW)
     &  .OR.(IWRKROW.LT.IOUTROW)
     &  .OR.(IWRKROW.GT.500)) IRC=1
cc      print *,'rg_ll check point 4 = ',IRC
      IF ((IWRKCOL.LT.IOUTCOL).OR.(IWRKCOL.GT.502)) IRC=1
cc      print *,'rg_ll check point 5 = ',IRC
C***********************************************************************
C*****  Put thinned grid data into RWORK  ******************************
      IF (IRC.EQ.0) THEN
        ICOUNT=1
        DO IA=1,IINROW  ! Loop over input grid rows
C*****  Check the grid sizes  ******************************************
         IF ((IINPNTS(IA).GT.500)
     &      .OR.(IINPNTS(IA).GT.IWRKCOL)
     &      .OR.(IINPNTS(IA).LT.1)) IRC=1
C***********************************************************************
         DO IB=1,IINPNTS(IA)     ! Loop over input grid points
C*****  If the grid sizes are okay then carry on  **********************
           IF (IRC.EQ.0) THEN
             IF (ICOUNT.GT.ISIZEIN) IRC=1
             RWORK(IA,IB)=RTGDATA(ICOUNT)
             ICOUNT=ICOUNT+1
           END IF
C***********************************************************************
         END DO   ! End points loop
        END DO     ! End rows loop
      END IF
C***********************************************************************
C*****  If the grid sizes are okay then carry on  **********************
      IF (IRC.EQ.0) THEN
******  Call the interpolating routine  ********************************
        CALL TG_TO_LL(IINROW,IINPNTS,IOUTROW,IOUTCOL,
     &                  IWRKROW,IWRKCOL,RWORK)
************************************************************************
******  Put the results into RLLDATA  **********************************
        ICOUNT=1
        DO IE=1,IOUTROW
          DO IF=1,IOUTCOL
            RLLDATA(ICOUNT)=RWORK(IE,IF)
            ICOUNT=ICOUNT+1
          END DO
        END DO
************************************************************************
      END IF
************************************************************************
cc    print *,'rg_ll: icount = ',icount-1
      RETURN
      END
