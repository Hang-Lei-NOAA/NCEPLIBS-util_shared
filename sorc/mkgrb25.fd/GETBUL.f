C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    GETBUL      Reads and Unpacks a GRIB Bulletin
C   PRGMMR: BOSTELMAN        ORG: NP11       DATE: 96-08-19
C
C ABSTRACT: Reads and unpacks a GRIB 0 or 1 bulletin from UKMET and
C           ECMWF files.
C
C PROGRAM HISTORY LOG:
C   96-08-19  W BOSTELMAN - ORIGINATOR
C   98-08-14  W BOSTELMAN - Removed RJTD logic 
C
C USAGE:    CALL  GETBUL (BDATA, NF, IN, PDS, KGDS, IO_STS)
C   INPUT ARGUMENT LIST:
C     IN       - Record no. of GRIB record to read
C     NF       - File no. of input GRIB data
C   OUTPUT ARGUMENT LIST: 
C     BDATA    - Unpacked GRIB bulletin data
C     PDS      - PDS of GRIB bulletin
C     KGDS     - GDS of GRIB bulletin
C     IO_STS   - Processing stats and run control parameters
C   INPUT FILES:
C     FT13F001 - bulfil1 .... bulfiln    - GRIB data files
C        to
C     FT23f001 
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE GETBUL (BDATA, NF, IN, PDS, KGDS, IO_STS)
C
      PARAMETER  (IUN3 = 13,  MSIZE = 5120)
      PARAMETER  (MXFILES = 11)
C
      CHARACTER * 1   MSGA(MSIZE)
      CHARACTER * 1   PDS(*)
      CHARACTER * 1   XXPDS(28)
      CHARACTER * 4   IDCNTR
      CHARACTER * 8   XPDS(4)
C
      REAL            BDATA(*)
C
      INTEGER         IDC
      INTEGER         IPDS (4)
      INTEGER         IO_STS(*)
      INTEGER         KGDS(200), KPDS(100), KPTR(20)
C
      LOGICAL         GRIB00, GRIB01, GRIDJ
      LOGICAL         KBMS(MSIZE)
      LOGICAL         INIT,  NO_IOERR1, NO_IOERR2
C
      EQUIVALENCE     (XPDS(1), XXPDS(1))
      EQUIVALENCE     (XPDS(1), IPDS(1))
      EQUIVALENCE     (IDC,     IDCNTR)
      SAVE
C
      DATA            GRIB00   / .FALSE./ , GRIB01/ .FALSE./
      DATA            GRIDJ    / .FALSE./
      DATA            INIT     / .TRUE./
      DATA            NO_IOERR1/ .TRUE./, NO_IOERR2/ .TRUE./
C
        
        IF (INIT) THEN
C ...... Open Input Files
          IUN3X  = IUN3 - 1
          IUNX   = IUN3X
          MSGNO  = 0
          NFILES = IO_STS(9)
          DO I = 1, NFILES
            IUNX = IUNX + 1
            OPEN (UNIT=IUNX,  FORM='UNFORMATTED'
     &           ,ACCESS='DIRECT',RECL=MSIZE,IOSTAT=MERRS)
            IF (MERRS .NE. 0) THEN
              PRINT *, 'OPEN ERROR ON INPUT FILE NO. ', I, ' UNIT = '
     &               , IUNX
              MSGNO = 10
              NO_IOERR1 = .FALSE.
            ENDIF
          END DO
C
C .... Initialize Processing Control Variables and Counters
          IDC    = IO_STS(6)
          IF (IDCNTR .EQ. 'EGRR' ) THEN
            GRIB01 = .TRUE.
          ELSEIF (IDCNTR .EQ. 'ECMF') THEN
            GRIB01 = .TRUE.
          ELSEIF (IDCNTR .EQ. 'RJTD') THEN
            GRIDJ  = .TRUE.
          ENDIF
          KNTBUL = 0
          KNTLR  = 0
          INIT = .FALSE.
        ENDIF
C
        IF (NO_IOERR1) THEN   ! Read and unpack Bulletin
C
          NO_IOERR2 = .TRUE.
          IUNX     = IUN3X + NF
          READ (IUNX, REC=IN, IOSTAT=IORERR) MSGA
C
          KNTLR = KNTLR + 1
          IF (IORERR .NE. 0) THEN
            NO_IOERR2 = .FALSE.
            IF (IORERR .GT. 0) THEN
              PRINT *, '**** READ ERROR DETECTED !!! **** '
              print *, 'IORERR = ',IORERR, 'KNTLR = ',KNTLR
            ELSE
              PRINT *, '**** EOF DETECTED !!!! **** '
              MSGNO = 20
            ENDIF
          ENDIF
C
C .... Unpack Bulletin
C
          IF (NO_IOERR2) THEN
              IF (GRIB00) THEN
                CALL W3AI08 (MSGA, KPDS, KGDS, KBMS, BDATA, KPTR, KERR)
                IGRIBL = 3
                NSTART = KPTR(9)
                IF (KERR .NE. 0) THEN
                  PRINT *, '  W3AI08 GRIB UNPACKER ERROR = ', KERR
                ENDIF
              ELSEIF (GRIB01) THEN
                CALL W3FI63 (MSGA, KPDS, KGDS, KBMS, BDATA, KPTR, KERR)
                IGRIBL = KPTR(2)
                NSTART = KPTR(9) / 8
                IF (KRET .NE. 0) THEN
                  PRINT *, '  W3FI63 GRIB UNPACKER ERROR = ', KERR
                ENDIF
              ENDIF
              IPDSL  = KPTR(3)
C 
C ....  Get PDS from bulletin
              DO J = 1, IPDSL
                PDS(J) = MSGA(NSTART + IGRIBL + J)
              END DO
              IF (GRIB00) THEN   ! Set Parameter Table no.
                PDS(4) = CHAR (2)
              ENDIF
          ENDIF
        ENDIF
        KNTBUL = KNTBUL + 1
        IO_STS(1) = KNTLR
        IO_STS(2) = KNTBUL
        IO_STS(5) = MSGNO
        IO_STS(10)= KERR 
C
        RETURN
      END
