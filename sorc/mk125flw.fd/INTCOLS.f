C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    INTCOLS     INTERPOLATES IN NORTH/SOUTH DIRECTION
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: Interpolates a regular grid of global data onto a
C           grid having a different number of rows.
C
C PROGRAM HISTORY LOG:
C   93-02-04  R. BALE      - Originator (UK Met Office)
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL INTCOLS (IINROW,IINCOL,IOUTROW,
C         &               IGRDROW,IGRDCOL,RGRID)
C   INPUT ARGUMENT LIST:
C     IINROW   - I*4 , No. of rows  in input grid
C     IINCOL   - I*4 , No. of columns in input grid
C     IOUTROW  - I*4 , No. of rows in output grid
C     IGRDROW  - I*4 , No. of rows in workspace
C     IGRDCOL  - I*4 , No. of columns in workspace
C     RGRID    - REAL, Grid of input/output data and workspace
C   OUTPUT ARGUMENT LIST:
C     RGRID    - REAL, Grid of input/output data and workspace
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
      SUBROUTINE INTCOLS(IINROW,IINCOL,IOUTROW,
     &                   IGRDROW,IGRDCOL,RGRID)
C
      IMPLICIT NONE
C*****  Argument list  *************************************************
C IN
      INTEGER
     &    IINROW,    ! Number of rows on input grid
     &    IINCOL,    ! Number of columns
     &    IOUTROW,   ! Number of rows on output grid
     &    IGRDROW,   ! Number of rows in workspace
     &    IGRDCOL    ! Number of columns in workspace
C IN/OUT
      REAL
     &    RGRID(0:IGRDROW,IGRDCOL)  ! Grid of input/output data
     &                              ! and workspace
C OUT
C***********************************************************************
C*****  Other variables used  ******************************************
      INTEGER
     &    IOPPOS,
     &    IA,IB,IC,ID     ! Loop counters
      REAL
     &    RBEFORE(0:502), ! One column, before interpolation, with room
     &                    ! for 0th, N+1th and N+2th points
     &    RAFTER(500)     ! The column, after interpolation
************************************************************************
C*****  The subroutine starts here  ************************************
C     BEGIN
C*****  If number of rows on input and output grid don`t match  ********
C*****  then interpolate  **********************************************
        IF (IINROW.NE.IOUTROW) THEN
C*****  Add the 0th and N+1th rows  ************************************
          DO IA=1,IINCOL     ! Loop over columns
C           IOPPOS=MOD(IA+IINCOL/2,IINCOL)
C           IF (IOPPOS.EQ.0) IOPPOS=IINCOL
C           RGRID(0,IA)=RGRID(2,IOPPOS)
C           RGRID(IINROW+1,IA)=RGRID(IINROW-1,IOPPOS)
            RGRID(0,IA)=RGRID(1,IA)
            RGRID(IINROW+1,IA)=RGRID(IINROW,IA)
          END DO   ! End columns loop
C***********************************************************************
C*****  Extract a column from RGRID  ***********************************
          DO IB=1,IINCOL  ! Loop over columns
            DO IC=0,IINROW+1   ! Loop over input grid rows
              RBEFORE(IC)=RGRID(IC,IB)
            END DO   ! End rows loop
C***********************************************************************
C*****  Put in the last (south pole) point for this column  ************
            RAFTER(IOUTROW)=RBEFORE(IINROW)
C***********************************************************************
C*****  Do the interpolation  ******************************************
            CALL INTERP(IINROW-1,IOUTROW-1,RBEFORE,RAFTER)
C***********************************************************************
C*****  Put the new column back into RGRID  ****************************
            DO ID=1,IOUTROW  ! Loop over output grid rows
              RGRID(ID,IB)=RAFTER(ID)
            END DO ! End rows loop
          END DO     ! End columns loop
C***********************************************************************
        END IF
C***********************************************************************
      RETURN
      END
