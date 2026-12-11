C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C
C SUBPROGRAM:    ED0TO1      CONVERTS GRIB ED. 0 UNITS TO ED. 1
C   PRGMMR: BOSTELMAN        ORG: NP11     DATE: 96-08-19
C
C ABSTRACT: GRIB DATA IN ED. 0 UNITS IS RESCALED TO GRIB ED. 1 
C           UNITS.
C
C PROGRAM HISTORY LOG:
C   96-08-19  W. BOSTELMAN   ORIGINATOR
C
C USAGE:    CALL ED0TO1 (FLD, NPTS, IPDS)
C   INPUT ARGUMENT LIST:
C     FLD      - Bulletin data ed. 0 units
C     NPTS     - No. of points in field
C     IPDS     - PDS of ed 0. bulletin
C
C   OUTPUT ARGUMENT LIST:
C     FLD      - Bulletin data ed. 1 units
C     IPDS     - PDS of ed. 1 bulletin
C
C   SUBPROGRAMS CALLED: NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE ED0TO1 (FLD, NPTS, IPDS)
C
      REAL      ADDEND(24), FACTOR(24)
      REAL      FLD(*)
C
      INTEGER   IPDS(*)
      INTEGER   IPDS8(24)
      INTEGER   NPTS
C
      SAVE
C ....................  SLP   HT        TMP         RH         U   V
      DATA      ADDEND  /0.,   0., 0., 273.15, 8*0., 0., 9*0., 0., 0. /
      DATA      FACTOR  /100.,10., 1.,   1.,   8*1., 1., 9*1., 1., 1. /
      DATA      IPDS8   /2,    7,  0,   11,    8*0, 52,  9*0, 33, 34  /
C
C / / / / /
C
      IPDS(1) = 28
      IPDS(2) =  2
      IPDS8X  = IPDS(8)
      IPDS(8) = IPDS8(IPDS8X)
      IPDS(23)= 20  !  Temp. Get from Date Word, i.e.(<=99)=20 else 21
      ADDX    = ADDEND(IPDS8X)
      FACTX   = FACTOR(IPDS8X)
      ADD0    = 0.
      FACT1   = 1.
C
      IF (ADDX .NE. ADD0  .OR. FACTX .NE. FACT1) THEN
        DO I = 1, NPTS
          FLD(I) = FLD(I) * FACTX  + ADDX
        END DO
      ENDIF
C
      RETURN
      END
