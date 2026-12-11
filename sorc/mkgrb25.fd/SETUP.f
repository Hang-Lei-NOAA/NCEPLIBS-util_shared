C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    SETUP       Reads Processing Control Data
C   PRGMMR: BOSTELMAN        ORG: NP11       DATE: 96-08-19
C
C ABSTRACT: Reads Processing Control data and parameters, i.e.,
C           Run Date, Originating Center, Header List, # of files.
C
C PROGRAM HISTORY LOG:
C   96-08-19  W BOSTELMAN - ORIGINATOR
C
C USAGE:    CALL  SETUP (IPROC, ISETCOUNT, IO_STS, NUMSETS)
C   INPUT ARGUMENT LIST: NONE
C   OUTPUT ARGUMENT LIST: 
C     IPROC    - Processing control parameters
C     ISETCOUNT- No. of areas in sets
C     IO_STS   -  KNTLR, KNTBUL, JTOTLB, NMISSB, MSGNO, ICTL, JSIZB
C    ...........   ,INDATE, NFILES, KERR
C        KNTLR - NO. OF LOGICAL RECORDS READ
C        KNTBUL- NO. OF BULLETINS READ
C        JTOTLB- NO. OF GRIB BULLETINS PROCESSED
C        NMISSB- NO. OF MISSING GRIB BULLETINS
C        MSGNO - MESSAGE NO. FOR ERROR NO.
C        IDCNTR- Originating Center ID.
C        JSIZB - SIZE OF BULLETIN
C        INDATE- REFERENCE DATE FOR RUN
C        NFILES- NO. OF OUTPUT FILES USED
C        KERR  - Error return from unpacking routine
C     NUMSETS  - No. of sets  process
C
C   INPUT FILES:
C     FT11F001 - hdrfile,  Header list and date
C     FT12F001 - hdrinv,   Bullein processing information
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE SETUP (IPROC, ISETCOUNT, IO_STS, NUMSETS)
C
      PARAMETER    (IUN1 = 11, IUN2 = 12, IUN3 = 12 )
      PARAMETER    (MXHDRS = 7000, NRECS = 2000)
C
      CHARACTER *4 IDCNTR
      CHARACTER *4 INDATE
      CHARACTER *6 BULPRO_ID
      CHARACTER *6 HDRLIST(MXHDRS)
C
      INTEGER      IDC, IDT
      INTEGER      IO_STS(*)
      INTEGER      IPROC (NRECS,4)
      INTEGER      ISETCOUNT (NRECS)
      INTEGER      NSET (MXHDRS)
C
      LOGICAL      HDRINV (MXHDRS)
C
      EQUIVALENCE  (IDC, IDCNTR)
      EQUIVALENCE  (IDT, INDATE)
C
      SAVE
C
      DATA      HDRINV    / MXHDRS * .FALSE./
C
        READ (IUN1, IOSTAT=IORER1) INDATE, BULPRO_ID, IDCNTR
     &        , NUMHDRS, HDRLIST, NSET
        IF (IORER1 .NE. 0) THEN
          PRINT *, '  *****  Read Error on Input File Unit ',IUN1
          IO_STS(5) = 30
        ENDIF
C
        READ (IUN1,IOSTAT=IORER1) NFILES, NUMSETS, IPROC
        IF (IORER1 .NE. 0) THEN
          PRINT *, '  *****  Read Error on Input File Unit ',IUN1
          IO_STS(5) = 30
        ENDIF
C
        READ (IUN2,IOSTAT=IORER2) ISETCOUNT, HDRINV
C
        IF (IORER2 .NE. 0) THEN
          PRINT *, '  *****  Read Error on Input File Unit ',IUN2
          IO_STS(5) = 30
        ENDIF
C
        IO_STS(6) = IDC
        IO_STS(8) = IDT
        IO_STS(9) = NFILES
        PRINT *,' '
        PRINT *,' Making 2.5 degree GRIB bulletins from ',IDCNTR,
     &          ' data for date: ',INDATE
C
        RETURN
      END
