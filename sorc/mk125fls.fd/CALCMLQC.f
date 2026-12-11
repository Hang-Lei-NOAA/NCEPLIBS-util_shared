C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    CALCMLQC    CALCULATES COEFFICIENTS OF TCHEBY POLYNOM
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-03-21
C
C ABSTRACT: Calculates the coefficients m,l,q,c such that
C           y=mP0(z)+lP1(z)+qP2(z)+cP3(z) fits four points with
C           z=-1.5,-0.5,0.5,1.5, where the P`s are the first four
C           Tchebycheff polynomials.
C
C PROGRAM HISTORY LOG:
C   93-02-04  R. BALE      - Originator (UK Met Office)
C   95-03-21  W. BOSTELMAN - Added DOCBLOCK
C
C USAGE:    CALL  CALCMLQC (RFUNC1,RFUNC2,RFUNC3,RFUNC4,
C          &                RMEAN ,RLINEA,RQUADR,RCUBIC)
C   INPUT ARGUMENT LIST:
C     RFUNC1   - REAL, Value of function 1 at original point
C     RFUNC2   - REAL, Value of function 2 at original point
C     RFUNC3   - REAL, Value of function 3 at original point
C     RFUNC4   - REAL, Value of function 4 at original point
C   OUTPUT ARGUMENT LIST:
C     RMEAN  \
C     RLINEA  }- REAL, The values of the coefficients for the first
C     RQUADR  }        four Tchebycheff polynomials.
C     RCUBIC /
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
      SUBROUTINE  CALCMLQC(RFUNC1,RFUNC2,RFUNC3,RFUNC4,
     &                     RMEAN ,RLINEA,RQUADR,RCUBIC)
C
C*****  Argument list  *************************************************
      REAL
     &    RFUNC1, ! \
     &    RFUNC2, !  } The values at the points to be intepolated
     &    RFUNC3, !  } between.
     &    RFUNC4, ! /
     &    RMEAN , ! \
     &    RLINEA, !  } The values of the coefficients for the first
     &    RQUADR, !  } four Tchebycheff polynomials.
     &    RCUBIC  ! /
C***********************************************************************
C*****  The subroutine starts here  ************************************
C     BEGIN
C*****  Calculate m  ***************************************************
        RMEAN =(RFUNC1+RFUNC2+RFUNC3+RFUNC4)/4.0
C***********************************************************************
C*****  Calculate l  ***************************************************
        RLINEA=(3.0*(RFUNC4-RFUNC1)+RFUNC3-RFUNC2)/20.0
C***********************************************************************
C*****  Calculate q  ***************************************************
        RQUADR=(RFUNC1-RFUNC2-RFUNC3+RFUNC4)/4.0
C***********************************************************************
C*****  Calculate c  ***************************************************
        RCUBIC=(3.0*(RFUNC2-RFUNC3)-RFUNC1+RFUNC4)/20.0
C***********************************************************************
      RETURN
      END
