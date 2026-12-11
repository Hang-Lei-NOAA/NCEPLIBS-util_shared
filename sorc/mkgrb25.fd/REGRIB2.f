C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C
C SUBPROGRAM: REGRIB2        Repacks 2.5 Deg. Grids into GRIB
C   PRGMMR: Bostelman        ORG: NP11        DATE: 96-08-19
C
C ABSTRACT: 2.5  global fields are transformed into grid type 2 
C           and repacked into GRIB format.
C
C PROGRAM HISTORY LOG:
C   96-08-19  W. J. Bostelman
C
C USAGE:    CALL REGRIB2 (FLD, NPTS, GRDNO, PDS, KGDS, KBUF, ITOT)
C   INPUT ARGUMENTS:
C     FLD   -  Global 2.5 deg field 
C     NPTS  -  No. of points in field
C     GRDNO -  Grid type no. of GRIB bulletin
C     KGDS  -  GDS of bulletin
C     PDS   -  GRIB pds associated with field
C   OUTPUT ARGUMENTS:
C     KBUF  -  Packed grid type 2 in GRIB format
C     ITOT  -  Length of GRIB record in KBUF
C
C   SUBPROGRAMS CALLED:
C     LIBRARY:  IDSDEF, W3FI69, W3FI72, W3FP11
C     UNIQUE :  ED0TO1
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE : CRAY
C$$$
C
      SUBROUTINE  REGRIB2 (FLD, NPTS, GRDNO, PDS, KGDS, KBUF, ITOT)
C
      PARAMETER     (IPTSM = 144, JPTSM = 29)
C
      REAL          FLD(*)
C
      INTEGER       IBUF
      INTEGER       IBDSFL(12)
      INTEGER       IBMAP (10512)
      INTEGER       IPDS(27)
      INTEGER       JPDS(4)
      INTEGER       IDS (255)
      INTEGER       IFLD (10512)
      INTEGER       IGDS1(18)
      INTEGER       GRDNO
      INTEGER       KGDS(*)
C
      CHARACTER*1   BLANK
      CHARACTER*1   KBUF(*)
      CHARACTER*1   PDS(*)
      CHARACTER*1   KPDS(28)
      CHARACTER*86  KTITLE
      CHARACTER*132 TITLE
C
      LOGICAL       INIT
C
      EQUIVALENCE   (KTITLE,TITLE)
      EQUIVALENCE   (KPDS(1), JPDS(1))
C
      SAVE
C
      DATA  BLANK /' '/
      DATA  IBDSFL/ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0/
      DATA  IBFLAG/ 0/, IBITL/ 0/
     &      IPFLAG/ 0/, ITYPE/ 0/
      DATA  ICOMP / 0 /
      DATA  INIT  /.TRUE./
      DATA  IPTV  / 2 /
C
      IF (INIT) then   ! Initialize scale factors
        IDS  = 0
        CALL IDSDEF (IPTV, IDS)
        INIT = .FALSE.
      ENDIF
C
      NSIZE3 = NPTS * 3
      IBLEN =  NPTS
      TITLE = ' '
      IBMAP = 1
C
      DO J = 1, NSIZE3
        KBUF(J) = BLANK
      END DO
C       CONVERT PDS INTO 25 WORD INTEGER ARRAY
C
      CALL W3FI69(PDS,IPDS)
C
C       SET GRID GRID TYPE TO 45, 1.25 DEG (288 x 145)
C       AND MAKE PACKED GRIB RECORD
C
        IGRID    = GRDNO
        IGFLAG   = 0
        IF (IGRID .EQ. 255 .AND. NPTS .EQ. 144*29) THEN
C ...... GDS for 2.5x2.5 Tropical Band, -35 to 35N, 0 to 357.5 E
          IGFLAG = 1
          IGDS1(1) = 0
          IGDS1(2) = 255
          IGDS1(3) = 0
          IGDS1(4) = IPTSM
          IGDS1(5) = JPTSM
          IGDS1(6) = KGDS(4)
          IGDS1(7) = KGDS(5)
          IGDS1(8) = KGDS(6)  !  Res. Flag = 128
          IGDS1(9) = KGDS(7)
          IGDS1(10)= 357500
          IGDS1(11)= KGDS(9)
          IGDS1(12)= KGDS(10)
          IGDS1(13)= KGDS(11) !  Scan Flag = 0
          IGDS1(14)= 0
          IGDS1(15)= 0
          IGDS1(16)= 0
          IGDS1(17)= 0
          IGDS1(18)= 0
        ENDIF
C
        IF (IPDS(1) .LT. 28) THEN
          CALL ED0TO1 (FLD, NPTS, IPDS)  ! Redefine PDS and rescale data
        ENDIF
        IPDS(5)  = GRDNO
CCC     IPDS(6)  = 0               ! No GDS
CCC     IPDS(7)  = 0               ! No BDS
        IPDS(25) = IDS (IPDS(8))   ! SET SCALING FACTOR FOR DATA TYPE
        DO I = 1, 28
          KPDS(I) = PDS(I)
        END DO
C
C .... Repack into GRIB Format
C
        CALL W3FI72(ITYPE,FLD,IFLD,IBITL,
     &                IPFLAG,IPDS,PDS,
     &                IGFLAG,IGRID,IGDS1,ICOMP,
     &                IBFLAG,IBMAP,IBLEN,
     &                IBDSFL,
     &                IPTS,KBUF,ITOT,JERR)
        IF (JERR.NE.0)  THEN ! Flag to Exclude in Output
          PRINT *,' W3FI72 ERROR = ',JERR
          ITOT = 0 
        ENDIF
C
        CALL W3FP11(KBUF(1),KBUF(9),KTITLE,IER)
        IF (IER.NE.0) PRINT *, ' W3FP11 ERROR = ',IER
CCC     PRINT *, ' TITLE = ',KTITLE(1:86)
C
      RETURN
      END
