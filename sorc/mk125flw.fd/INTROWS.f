C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    INTROWS       INTERPOLATES IN THE EAST/WEST DIRECTION
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: Transfers data from a grid with a varying number of
C           points per row onto a regular grid, having the same
C           number of rows. Uses a cubic interpolation.
C
C PROGRAM HISTORY LOG:
C   93-02-04  R. BALE      - Originator (UK Met Office)
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL INTROWS(IINROW,IINPNTS,IOUTCOL,
C         &              IGRDROW,IGRDCOL,RGRID)
C   INPUT ARGUMENT LIST:
C     IINROW   - I*4 , No. of rows  in input grid
C     IINPNTS  - I*4 , No. of points in each row of input grid
C     IOUTCOL  - I*4 , No. of columns in output grid
C     IGRDROW  - I*4 , No. of rows in workspace
C     IGRDCOL  - I*4 , No. of columns in workspace
C     RGRID    - REAL, Input/output grid and workspace
C   OUTPUT ARGUMENT LIST:
C     RGRID    - REAL, Input/output grid and workspace
C
C   SUBPROGRAMS CALLED:
C    LIBRARY:
C      UNIQUE: - INTERP
C      W3LIB : - NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
      SUBROUTINE INTROWS(IINROW,IINPNTS,IOUTCOL,
     &                   IGRDROW,IGRDCOL,RGRID)
C
      IMPLICIT NONE
C*****  Argument list  *************************************************
C IN
      INTEGER
     &    IINROW,    ! Number of rows in the input grid
     &    IINPNTS(IINROW), ! No. of columns in each row input grid
     &    IOUTCOL,   ! The number of columns in the output grid
     &    IGRDROW,   ! The number of rows in workspace
     &    IGRDCOL    ! The number of columns in workspace
C IN/OUT
      REAL
     &    RGRID(0:IGRDROW,IGRDCOL)  ! The input/output grid
     &                              ! and workspace
C***********************************************************************
C*****  Other variables  ***********************************************
      REAL
     &    RBEFORE(0:502), ! One row, before interpolation occurs
     &    RAFTER(500)     ! The row, after interpolation occurs
      INTEGER
     &    ITHIS,     ! Current value of IINPNTS
     &    IA,IB,IC,ID,IE  ! Loop counters
C***********************************************************************
C*****  The subroutine starts here  ************************************
C     BEGIN
C*****  Make all values at the poles the same  *************************
C***    DO IB=2,IOUTCOL   ! Loop over output columns
C***      RGRID(1,IB)=RGRID(1,1)
C***      RGRID(IINROW,IB)=RGRID(IINROW,1)
C***    END DO  ! End columns loop
C***********************************************************************
        DO IC=1,IINROW    ! Loop over rows
C***    DO IC=2,IINROW-1  ! Loop over rows
C*****  Set indicator for the current row  *****************************
          ITHIS=IINPNTS(IC)
C***********************************************************************
C*****  If number of points on input and output rows don`t match  *****
C*****  then interpolate  **********************************************
          IF (ITHIS.NE.IOUTCOL) THEN
C*****  Extract a row from RGRID  **************************************
            DO ID=1,ITHIS ! Loop over input grid columns
              RBEFORE(ID)=RGRID(IC,ID)
            END DO   ! End columns loop
C***********************************************************************
C*****  Add 0th, N+1th and N+2th points  *******************************
            RBEFORE(0)=RBEFORE(ITHIS)
            RBEFORE(ITHIS+1)=RBEFORE(1)
            RBEFORE(ITHIS+2)=RBEFORE(2)
C***********************************************************************
C*****  Do the interpolating  ******************************************
            CALL INTERP(ITHIS,IOUTCOL,RBEFORE,RAFTER)
C***********************************************************************
C*****  Put new row back into RGRID  ***********************************
            DO IE=1,IOUTCOL    ! Loop over output grid columns
              RGRID(IC,IE)=RAFTER(IE)
            END DO   ! End columns loop
C***********************************************************************
          END IF
C***********************************************************************
        END DO  ! End rows loop
C***********************************************************************
      RETURN
      END
