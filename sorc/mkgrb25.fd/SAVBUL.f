C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM:    SAVBUL      PACKS AND SAVES BULLETINS TO GRIB FILES
C   PRGMMR: BOSTELMAN        ORG: NP11     DATE: 96-08-19
C
C ABSTRACT: FROM GLOBAL 2.5 DEG FIELDS THE DATA IS CONVERTED BACK INTO 
C           GRIB BULLETIN FORMAT AND SAVED.
C
C PROGRAM HISTORY LOG:
C   96-08-19  W.J. BOSTELMAN - ORIGINATOR
C
C USAGE:   CALL SAVBUL (BDATA, NPTS, GRDNO, MORBUL, NFILE, PDS, KGDS
C                       , JBULS)
C
C   INPUT ARGUMENT LIST:
C    BDATA  - GRIB bulletin data to save
C    NPTS   - No. of grid points in field
C    GRDNO  - Grid type no.
C    MORBUL - L*1, INDICATES WHEN AN END OF FILE REACHED(.F.)
C    NFILE  - File no. of output file
C    PDS    - PDS of GRIB bulletin
C    KGDS   - GDS of GRIB   "
C
C   OUTPUT ARGUMENT LIST:
C    JBULS  - Processing counter for bulletins
C
C   SUBPROGRAMS CALLED:
C     LIBRARY:  - NONE
C     UNIQUE :  - REGRIB2
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE SAVBUL (BDATA, NPTS, GRDNO, MORBUL, NFILE, PDS, KGDS
     &                  , JBULS)
C
      PARAMETER     (NOUT = 51)
      PARAMETER     (MXSIZE = 144*73)
C
      REAL          BDATA(*)
C
      CHARACTER*1   KBUF(MXSIZE*3)
      CHARACTER*1   PDS(*)
      CHARACTER*1   PPDS(28)
C
      INTEGER       IBUF(MXSIZE)
      INTEGER       GRDNO, NFILE, NPTS
      INTEGER       JBULS(*)
      INTEGER       KGDS(*)
C
      LOGICAL       INIT, MORBUL
C
      EQUIVALENCE   (KBUF(1), IBUF(1))
C
      SAVE
C
      DATA  INIT  /.TRUE./
      DATA  PPDS  / 28 * ' ' /
C
        NF    = NFILE
        NOUTF = NOUT + NF - 1
C
        CALL REGRIB2 (BDATA, NPTS, GRDNO, PDS, KGDS, KBUF, ITOT)
        IF (ITOT .GT. 0) THEN
C
C ...... Check PDS for Repeaters, If found skip output.
          I     = 1
          DO WHILE ( PPDS(I) .EQ. PDS(I) .AND. I .LE. 28 )
            I = I + 1
          END DO
          IF ( I .NE. 29 ) THEN
            WRITE (NOUTF, IOSTAT=NERR) (KBUF(J),J=1,ITOT)
C
            IF (NERR .NE. 0) THEN
              PRINT *, ' WRITE ERROR ON OUTPUT FILE NO. ', NF,
     &                 ' , UNIT = ', NOUTF
              PRINT *, ' *****  ERROR = ', NERR, '  *****'
            ENDIF
            JBULS(NF) = JBULS(NF) + 1
            DO I = 1, 28
              PPDS (I) = PDS (I)
            END DO
          ENDIF
        ENDIF
C
        IF (.NOT. MORBUL) THEN
          NOUTF = NOUT - 1
          DO I = 1, NF
            CLOSE (NOUTF + I)
          END DO
        ENDIF
C
      RETURN
      END
