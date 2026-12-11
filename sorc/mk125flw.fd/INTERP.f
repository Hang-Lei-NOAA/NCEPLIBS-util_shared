C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    INTERP      INTERPOLATES A LINE OF DATA TO NEW RESOL.
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: Interpolates a line of continuous data onto another
C           line having a different number of points using a cubic
C           interpolation.
C
C PROGRAM HISTORY LOG:
C   93-02-04  R. BALE      - Originator (UK Met Office)
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
c USAGE:    CALL  INTERP(IOLDM,INEWN,ROLDLIN,RNEWLIN)
C   INPUT ARGUMENT LIST:
C     IOLDM    - I*4 , No. of points on the original line, M
C     INEWM    - I*4 , No. of points on the new line, M
C     ROLDLIN  - REAL, Data on original line plus 0th, M+1, and
C                      M+2 points
C   OUTPUT ARGUMENT LIST:
C     RNEWLIN  - REAL, Data interpolated on the new line, M
C
C   SUBPROGRAMS CALLED:
C    LIBRARY:
C      UNIQUE: - CALCMLQC
C      W3LIB : - NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
      SUBROUTINE  INTERP(IOLDM,INEWN,ROLDLIN,RNEWLIN)
C
      IMPLICIT NONE
C*****  Argument list  *************************************************
C IN
      INTEGER
     &    IOLDM,     ! No. of points on the original line, M
     &    INEWN      ! No. of points on the new line, N
      REAL
     &    ROLDLIN(0:502), ! Data on original line plus 0th, M+1th,
     &                    ! and M+2th points
C OUT
     &    RNEWLIN(500)    ! The data interpolated onto the new line
C***********************************************************************
C*****  Other variables used  ******************************************
      REAL
     &    RAPPROP    ! The position on the old line corresponding to
     &               ! the required point on the new line
      INTEGER
     &    IAPPTRN,   ! Truncated value of RAPPROP
     &    ILAST,     ! Value of IAPPTRN in the last pass thro` the loop
     &    IA    ! Loop counter
      REAL
     &    RFUNC1,    ! \
     &    RFUNC2,    !  } Values on the original line to be used for
     &    RFUNC3,    !  } the interpolation
     &    RFUNC4     ! /
      REAL
     &    RMEAN,     ! \
     &    RLINEA,    !  } Coefficients used for the interpolation
     &    RQUADR,    !  }
     &    RCUBIC     ! /
C***********************************************************************
C*****  The subroutine starts here  ************************************
C     BEGIN
        DO IA=1,INEWN     ! Loop over points
C*****  Find the appropriate point on the old line  ********************
          RAPPROP=REAL(IOLDM*(IA-1))/REAL(INEWN)+1.0
          IAPPTRN=INT(RAPPROP)
C***********************************************************************
C*****  If the points on the two lines match up, don`t interpolate  ****
          IF (RAPPROP.EQ.REAL(IAPPTRN)) THEN
            RNEWLIN(IA)=ROLDLIN(IAPPTRN)
C***********************************************************************
          ELSE
C*****  If the coefficients for cubic equation have not yet been  ******
C*****  found then calculate them by calling the subroutine       ******
            IF (IAPPTRN.NE.ILAST) THEN
              RFUNC1=ROLDLIN(IAPPTRN-1)
              RFUNC2=ROLDLIN(IAPPTRN)
              RFUNC3=ROLDLIN(IAPPTRN+1)
              RFUNC4=ROLDLIN(IAPPTRN+2)
              CALL CALCMLQC(RFUNC1,RFUNC2,RFUNC3,RFUNC4,
     &                      RMEAN,RLINEA,RQUADR,RCUBIC)
            END IF
C***********************************************************************
C*****  Do the interpolating  ******************************************
            RAPPROP=RAPPROP-REAL(IAPPTRN)-0.5
            RNEWLIN(IA)=RMEAN
     &                 +2*RLINEA*RAPPROP
     &                 +RQUADR*(RAPPROP*RAPPROP-1.25)
     &                 +RCUBIC*(3.333333*RAPPROP*RAPPROP*RAPPROP
     &                         -6.833333*RAPPROP)
C***********************************************************************
C*****  Update indicator for checking if call to CALCMLQC needed  ******
            ILAST=IAPPTRN
C***********************************************************************
          END IF
C***********************************************************************
        END DO  ! End points loop
      RETURN
      END
