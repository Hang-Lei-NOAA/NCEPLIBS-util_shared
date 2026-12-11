C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C
C SUBPROGRAM:    BULSIZE      DETERMINES SIZE OF GRIB BULLETINS
C   PRGMMR: BOSTELMAN        ORG: NP11    DATE: 96-07-25
C
C ABSTRACT:  DETERMINES THE SIZE OF A GRIB ED. 0 BULLETIN BY ADDING
C            UP THE LENGTHS OF THE INDIVIDUAL SECTIONS PRESENT IN THE
C            MESSAGE.
C
C PROGRAM HISTORY LOG:
C   96-07-26  W. BOSTELMAN   - Originator
C
C USAGE     CALL BULSIZE (MSGA, LENBUL)
C   INPUT ARGUMENT LIST:
C     MSGA     - CHARACTER, Bulletin data
C
C   OUTPUT ARGUMENT LIST:
C     LENBUL   - INTEGER, Length of bulletin
C
C   SUBPROGRAMS CALLED:
C     LIBRARY: NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE BULSIZE ( MSGA, LENBUL)
C
      CHARACTER *1  MSGA(*)
C
      INTEGER       LENBUL
      INTEGER       MASK40, MASK80
C
      DATA          MASK40 / Z'0000000000000040' /
      DATA          MASK80 / Z'0000000000000080' /
C
      SAVE
C
        LENBUL = 0
        LENBMS = 0
        LENBDS = 0
        LENGDS = 0
        LENPDS = 0
        LENIND = 4
        LENEOR = 4
        IS = 1
        ISP = IS + LENIND
C
C .....Extract Length of PDS
        ISS = ISP
        KCNT = 0
        DO I = 0, 2
          KCNT = KCNT*256 + MOVA2I(MSGA(I+ISS))
        END DO
        LENPDS = KCNT
C
C .....Extract GDS, BMS Indicator
        IGDSBMS = MOVA2I(MSGA(IS+11))
C
        IF (IAND (IGDSBMS, MASK80) .NE. 0) THEN
C .........    Extract count from GDS
          ISS = LENPDS + ISP
          KCNT = 0
          DO I = 0, 2
            KCNT = KCNT*256 + MOVA2I(MSGA(I+ISS))
          END DO
          LENGDS = KCNT
        ENDIF
C
        IF (IAND (IGDSBMS, MASK40) .NE. 0) THEN
C .........    Extract count from BMS
          ISS = LENPDS + LENGDS + ISP
          KCNT = 0
          DO I = 0, 2
            KCNT = KCNT*256 + MOVA2I(MSGA(I+ISS))
          END DO
          LENBMS = KCNT
        ENDIF
C
C .......  Extract count from BDS
        ISS = LENPDS + LENGDS + LENBMS + ISP
        KCNT = 0
        DO I = 0, 2
          KCNT = KCNT*256 + MOVA2I(MSGA(I+ISS))
        END DO
        LENBDS = KCNT
C
C .... Total Length of Bulletin  =   the sum of its parts.
C
        LENBUL = LENIND + LENPDS + LENGDS + LENBMS + LENBDS + LENEOR
C
       RETURN
      END
