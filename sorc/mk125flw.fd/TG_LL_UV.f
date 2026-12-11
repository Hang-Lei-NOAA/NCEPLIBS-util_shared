C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    TG_LL_UV    THICKENS GLOBAL THINNED GRIDS TO REG. GRD
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: To convert a global thinned grid into a regular
C           lat/long grid using a cubic interpolation.
C           This is the version to use for u and v fields.
C
C PROGRAM HISTORY LOG:
C   93-02-16  R. BALE      - Originator
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL TG_LL_UV (IINROW,IINPNTS,ISIZEIN,RTGDATU,RTGDATV,
C         &                IOUTROW,IOUTCOL,ISIZOUT,IWRKROW,IWRKCOL,
C         &                RLLDATU,RLLDATV,RWORK,IRC)
C   INPUT ARGUMENT LIST:
C     IINROW   - I*4 , No. of rows  in input grid
C     IINPNTS  - I*4 , No. of points in each row of input grid
C     ISIZEIN  - I*4 , Size of input array
C     RTGDATU  - REAL, U data thinned
C     RTGDATV  - REAL, V data thinned
C     IOUTROW  - I*4 , No. of rows in output grid
C     IOUTCOL  - I*4 , No. of columns in output grid
C     ISIZOUT  - I*4 , Size of output array
C     IWRKROW  - I*4 , No. of rows in workspace
C     IWRKCOL  - I*4 , No. of columns in workspace
C   OUTPUT ARGUMENT LIST:
C     RLLDATU  - REAL, Array of U output data
C     RLLDATV  - REAL, Array of V output data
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
      SUBROUTINE TG_LL_UV(IINROW,IINPNTS,ISIZEIN,RTGDATU,RTGDATV,
     &                    IOUTROW,IOUTCOL,ISIZOUT,IWRKROW,IWRKCOL,
     &                    RLLDATU,RLLDATV,RWORK,IRC)
C
      IMPLICIT NONE
C******  Argument list  ************************************************
C IN
      INTEGER
     &    IINROW,    ! Number of rows in input grid
     &    IINPNTS(IINROW),     ! No. of points in each row of input grid
     &    ISIZEIN    ! Size of input arrays
      REAL
     &    RTGDATU(ISIZEIN),    ! Array containing u data (thinned)
     &    RTGDATV(ISIZEIN)     ! Array containing v data
      INTEGER
     &    IOUTROW,   ! Number of rows in output grid
     &    IOUTCOL    ! Number of columns in output grid
C IN
      INTEGER
     &    IWRKROW,   ! Number of rows in workspace
     &    IWRKCOL,   ! Number of columns in workspace
     &    ISIZOUT    ! Size of output arrays
C OUT
      REAL
     &    RLLDATU(ISIZOUT),    ! Array containing u data (lat/lon)
     &    RLLDATV(ISIZOUT)     ! Array containing v data
C WORKSPACE
      REAL
     &    RWORK(0:IWRKROW,IWRKCOL)  ! Workspace
C RETURN CODE
      INTEGER
     &    IRC   ! Return code, 0=success, 1=incorrect array bounds
C***********************************************************************
C******  Other variables used  *****************************************
      INTEGER
     &    ICOUNT,
     &    IA,IB,IC,ID,IE,IF,IG,IH,II,IJ,IK,   ! Loop counters
     &    ILAST,     ! The last point in the input array
     &    IPTSNOR,   ! Number of points at north pole
     &    IPTSSOU    ! Number of points at south pole
      REAL
     &    RUNPOLE,   ! u at north pole
     &    RVNPOLE,   ! v at north pole
     &    RUSPOLE,   ! u at south pole
     &    RVSPOLE,   ! v at south pole
     &    RDIREC,    ! \
     &    RSIND,     !  } Used to interpolate close to poles
     &    RCOSD      ! /
C***********************************************************************
C******  The subroutine starts here  ***********************************
C     BEGIN
C******  Check the array sizes  ****************************************
        IRC=0
        IF ((IINROW.LT.3).OR.(IINROW.GT.500))   IRC=1
        IF ((IOUTROW.LT.2).OR.(IOUTROW.GT.500)) IRC=1
        IF ((IOUTCOL.LT.2).OR.(IOUTCOL.GT.500)) IRC=1
        IF ((IWRKROW.LT.IINROW)
     &  .OR.(IWRKROW.LT.IOUTROW)
     &  .OR.(IWRKROW.GT.500)) IRC=1
        IF ((IWRKCOL.LT.IOUTCOL).OR.(IWRKCOL.GT.502)) IRC=1
C***********************************************************************
        IF (IRC.EQ.0) THEN
C******  Find the last point in the grid  ******************************
          ILAST=0
          DO IA=1,IINROW
            IF ((IINPNTS(IA).GT.500)
     &      .OR.(IINPNTS(IA).GT.IWRKCOL)
     &      .OR.(IINPNTS(IA).LT.1)) IRC=1
            ILAST=ILAST+IINPNTS(IA)
            IF (ILAST.GT.ISIZEIN)   IRC=1
          END DO
C***********************************************************************
        END IF
        IF (IRC.EQ.0) THEN
C******  Extract u and v from both poles  ******************************
          RUNPOLE=RTGDATU(1)
          RVNPOLE=RTGDATV(1)
          RUSPOLE=RTGDATU(ILAST)
          RVSPOLE=RTGDATV(ILAST)
C***********************************************************************
C******  Put thinned grid u data into RWORK  ***************************
          IPTSNOR=IINPNTS(1)
          IPTSSOU=IINPNTS(IINROW)
          IINPNTS(1)=IOUTCOL
          IINPNTS(IINROW)=IOUTCOL
          DO IB=1,IOUTCOL
            RDIREC=6.28319*REAL(IB-1)/REAL(IOUTCOL)
            RSIND=SIN(RDIREC)
            RCOSD=COS(RDIREC)
            RWORK(1,IB)=-RUNPOLE*RCOSD-RVNPOLE*RSIND
            RWORK(IINROW,IB)=RUSPOLE*RCOSD-RVSPOLE*RSIND
          END DO
          ICOUNT=IPTSNOR+1
          DO IC=2,IINROW-1
            DO ID=1,IINPNTS(IC)
              RWORK(IC,ID)=RTGDATU(ICOUNT)
              ICOUNT=ICOUNT+1
            END DO
          END DO
C***********************************************************************
C******  Call the interpolating routine  *******************************
          CALL TG_TO_LL(IINROW,IINPNTS,IOUTROW,IOUTCOL,
     &                  IWRKROW,IWRKCOL,RWORK)
C***********************************************************************
C******  Put the results into RLLDATU  *********************************
          IINPNTS(1)=IPTSNOR
          IINPNTS(IINROW)=IPTSSOU
          ICOUNT=1
          DO IF=1,IOUTCOL
            RLLDATU(ICOUNT)=RUNPOLE
            ICOUNT=ICOUNT+1
          END DO
          DO IE=2,IOUTROW-1
            DO IF=1,IOUTCOL
              RLLDATU(ICOUNT)=RWORK(IE,IF)
              ICOUNT=ICOUNT+1
            END DO
          END DO
          DO IF=1,IOUTCOL
            RLLDATU(ICOUNT)=RUSPOLE
            ICOUNT=ICOUNT+1
          END DO
C***********************************************************************
C******  Put thinned grid v data into RWORK  ***************************
          IINPNTS(1)=IOUTCOL
          IINPNTS(IINROW)=IOUTCOL
          DO IG=1,IOUTCOL
            RDIREC=6.28319*REAL(IG-1)/REAL(IOUTCOL)
            RSIND=SIN(RDIREC)
            RCOSD=COS(RDIREC)
            RWORK(1,IG)=RUNPOLE*RSIND-RVNPOLE*RCOSD
            RWORK(IINROW,IG)=RUSPOLE*RSIND+RVSPOLE*RCOSD
          END DO
          ICOUNT=IPTSNOR+1
          DO IH=2,IINROW-1
            DO II=1,IINPNTS(IH)
              RWORK(IH,II)=RTGDATV(ICOUNT)
              ICOUNT=ICOUNT+1
            END DO
          END DO
C***********************************************************************
C******  Call the interpolating routine  *******************************
          CALL TG_TO_LL(IINROW,IINPNTS,IOUTROW,IOUTCOL,
     &                  IWRKROW,IWRKCOL,RWORK)
C***********************************************************************
C******  Put the results into RLLDATV  *********************************
          IINPNTS(1)=IPTSNOR
          IINPNTS(IINROW)=IPTSSOU
          ICOUNT=1
          DO IF=1,IOUTCOL
            RLLDATV(ICOUNT)=RVNPOLE
            ICOUNT=ICOUNT+1
          END DO
          DO IE=2,IOUTROW-1
            DO IF=1,IOUTCOL
              RLLDATV(ICOUNT)=RWORK(IE,IF)
              ICOUNT=ICOUNT+1
            END DO
          END DO
          DO IF=1,IOUTCOL
            RLLDATV(ICOUNT)=RVSPOLE
            ICOUNT=ICOUNT+1
          END DO
C***********************************************************************
        END IF
      RETURN
      END
