      SUBROUTINE  REGRIB (CC, PDS, KBUF, ITOT)
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C
C SUBPROGRAM: REGRIB         Repacks 1.25 Grids into GRIB
C   PRGMMR: Bostelman        ORG: W/NMC42     DATE: 95-05-10
C
C ABSTRACT: UK 1.25 global fields are transformed into grid type 45
C           and repacked into GRIB format.
C
C PROGRAM HISTORY LOG:
C   95-05-10  W. J. Bostelman
C
C USAGE:    CALL REGRIB (CC, PDS, KBUF, ITOT)
C   INPUT ARGUMENTS:
C     CC    -  Global 1.25 deg field constructed from grids 37-44
C     PDS   -  GRIB pds associated with field
C   OUTPUT ARGUMENTS:
C     KBUF  -  Packed grid type 45 in GRIB format
C     ITOT  -  Length of GRIB record in KBUF
C
C ATTRIBUTES:
C   LANGUAGE: CRAY FORTRAN
C
C$$$
C
      PARAMETER     (II=288,JJ=145)
      PARAMETER     (NSIZE=II*JJ)
C
      REAL          D(NSIZE)
      REAL          CC(II,JJ)
      REAL          DD(II,JJ)
C
      INTEGER       IBDSFL(12)
      INTEGER       IBMAP(NSIZE)
      INTEGER       ID45(27)
      INTEGER       IDS (255)
      INTEGER       IFLD (NSIZE)
      INTEGER       IGDS1(18)
C
      CHARACTER*1   BLANK
      CHARACTER*1   KBUF(NSIZE*3)
      CHARACTER*1   PDS(*)
      CHARACTER*8   GRIB
      CHARACTER*86  KTITLE
      CHARACTER*132 TITLE
C
      LOGICAL*1  INIT
C
      EQUIVALENCE   (D(1),DD(1,1))
      EQUIVALENCE   (KTITLE,TITLE)
C
      SAVE
C
      DATA  BLANK /' '/
      DATA  IBDSFL/ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0/
      DATA  IBLEN / NSIZE /
      DATA  IBMAP / NSIZE * 1/
      DATA  ICOMP / 0 /
      DATA  IBFLAG/ 0/, IBITL/ 0/, IGFLAG/ 0/, IGRID/ 45/, IPFLAG/ 0/,
     &      ITYPE /0/
      DATA  INIT  /.TRUE./
      DATA  IPTV  / 2 /
C
C1500 FORMAT ( ' TITLE = ',A86)
 1600 FORMAT ( ' W3FP11 ERROR = ',I3)
C
      IF (INIT) then   ! Initialize scale factors
        CALL IDSDEF (IPTV, IDS)
        INIT = .FALSE.
      ENDIF
      DO J = 1,132
        TITLE(J:J) = BLANK
      END DO
C
      DO J = 1, NSIZE*3
        KBUF(J) = BLANK
      END DO
C
C        Change map so 30.0W left edge is 0.0E.
C
      do j = 1,JJ
        do i = 25,II
          dd(i-24,j) = cc(i,j)
        end do
      end do
C
      do j = 1,JJ
        do i = 1,24
          dd(i+264,j) = cc(i,j)
        end do
      end do
C
C        Flip the map so 1st point is 90.0N, 0.0E
C
      do j = 1,JJ-((JJ+2)/2)
        do i = 1,II
          temp         = dd(i,j)
          dd(i,j)      = dd(i,JJ-j+1)
          dd(i,JJ-j+1) = temp
        end do
      end do
C
C       CONVERT PDS INTO 25 WORD INTEGER ARRAY
C
      CALL W3FI69(PDS,ID45)
C
C       SET GRID GRID TYPE TO 45, 1.25 DEG (288 x 145)
C       AND MAKE PACKED GRIB RECORD
C
      ID45(5)  = 45
      ID45(25) = IDS (ID45(8))   ! SET SCALING FACTOR FOR DATA TYPE
C
      CALL W3FI72(ITYPE,D,IFLD,IBITL,
     &                IPFLAG,ID45,PDS,
     &                IGFLAG,IGRID,IGDS1,ICOMP,
     &                IBFLAG,IBMAP,IBLEN,
     &                IBDSFL,
     &                NPTS,KBUF,ITOT,JERR)
      IF (JERR.NE.0) PRINT *,' W3FI72 ERROR = ',JERR
C
      CALL W3FP11(KBUF(1),KBUF(9),KTITLE,IER)
      IF (IER.NE.0) PRINT 1600,IER
CC      PRINT 1500,KTITLE(1:86)
C
      RETURN
      end
