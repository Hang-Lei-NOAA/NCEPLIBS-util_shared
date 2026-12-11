       PROGRAM MKGRB25
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C MAIN PROGRAM: UKMET_MKGRB25
C   PRGMMR: BOSTELMAN        ORG: NP11        DATE: 1999-09-27
C
C ABSTRACT:  Reads GRIB/GRID bulletins from ECMF, JMA, and ECMF
C            and forms a global 2.5 x 2.5 Degree field. Then the
C            field is packed into a GRIB bulletin format and 
C            written to an  output file.
C
C   THE NMC DOCUMENT, 'EXCHANGE FORMAT FOR WEATHER PRODUCT MESSAGES'
C   , DESCRIBES THE GRIB CODE (FM 92-VIII EXT. GRIB).
C   *** THIS PROGRAM WORKS ON ECMF, JMA, and UKMET GRIB BULLETINS  ***
C   ***  OUTPUT FILE PROCESSING ACTS CONCURRENTLY ON UP TO 12 FILES ***
C
C PROGRAM HISTORY LOG:
C   96-08-16  W BOSTELMAN - ORIGINATOR
C   96-12-18  W BOSTELMAN - Corrects an error which causes D+8
C                           processing to be skipped.
C   97-01-31  W BOSTELMAN - Adds processing of JMA GRID bulletins
C                           Flags for exclusion, data which had 
C                           unpacking errors.
C   97-02-04  W BOSTELMAN - Changes ECMWF Tropical Grid size to 
C                           144 x 29.
C   98-08-14  W BOSTELMAN - Removed W3LOG calls and RJTD refs, 
C                           coverted to f90, and made Y2K
C                           compliant.
C   99-02-01  W BOSTELMAN - Modified to run on IBM SP
C   99-09-03  W BOSTELMAN - Changed to process UK 2.5 GRIB 1 bulletins
C
C USAGE:
C
C   INPUT FILES:
C
C     FT11F001  hdrfile - Header list and date
C     FT12F001  hdrinv  - Bullein processing information
C     FT13F001  ecmgrb1, ecmgrb2      - ECMWF 
C               jmagrb                - RJTD 
C               ukmgrb1, ... ukmgrb12 - UKMET
C
C   OUTPUT FILES:
C
C     FT51F001  ecm25fil1, ecm25fil2     - ECMWF
C        to     jma25file                - RJTD    
C        to     ukm25f00 , ...ukm25f72x  - UKMET   
C     FT61F001    
C
C   SUBPROGRAMS CALLED:
C     LIBRARY: IDSDEF, XMOVEX, W3AI08, W3FI63, W3FI68, W3FI69, W3FI72,
C              W3FP11, W3FT01, W3TAGB, W3TAGE
C      UNIQUE: ED0TO1, FORMGLBE, FORMGLBU, F5TO25,
C              F25X25, GETBUL, PRTSUM, REGRIB2, SAVBUL, SETUP
C              UVPOLE
C
C   EXIT STATES:
C
C     COND = 0      NORMAL
C          = 30     INPUT GRIB FILE READ ERROR DETECTED
C          = 40     NO GRIB BULLETINS FOUND. CHECK SYSTEM DATE, TRANS
C                or INPUT GRIB FILE OPEN ERROR                    
C
C ATTRIBUTES:
C
C   LANGUAGE: FORTRAN 90
C   MACHINE:  CRAY
C
C$$$
C
      PARAMETER    (IPDSL = 28)
      PARAMETER    (IUN1  = 11, IUN2 = 12, IUN3 = 12 )
      PARAMETER    (MSIZE1 =  5120)
      PARAMETER    (MSIZE2 = 12000)
      PARAMETER    (MXHDRS = 7000, NRECS = 2000)
      PARAMETER    (NOUT  = 51, MXFILES = 12,  MXNOUT= 62)
C
      CHARACTER*1  PDS(IPDSL)
      CHARACTER*4  IDCNTR, NSTOP, ORGCEN
      CHARACTER*6  HDRLST(MXHDRS)
      CHARACTER*50 MSGX
C
CCC ..  IO_STS  / KNTLR, KNTBUL, JTOTLB, NMISSB, MSGNO, IDCNTR, JSIZB
CCC             ........... ,INDATE, NFILES, KERR /
C
      INTEGER      GRDNO, IDC
      INTEGER      IPROC (NRECS,4)
      INTEGER      ISETCOUNT (NRECS)
      INTEGER      IO_STS(10) ! USES VARIABLE LIST ABOVE
      INTEGER      KGDS(200)
      INTEGER      JBULS(MXFILES)
      INTEGER      NHDRS
C
      REAL         BDATA1(MSIZE1), BDATA2(MSIZE2)
C
      LOGICAL      HDRINV(MXHDRS)
      LOGICAL      MORBUL
C
      EQUIVALENCE  (IDC, IDCNTR)
C
      DATA IO_STS/ 10*0/  ! INITIAL VALUES
      DATA ISTOP / 0/
      DATA JBULS / MXFILES*0/
      DATA MORBUL/.TRUE./ ! INITIAL VALUES
C
C23456789012345678901234567890123456789012345678901234567890123456789012
C
C / / / / / .........  P R O G R A M  S T A R T  ......... / / / / /
C
      CALL W3TAGB('UKMET_MKGRB25',1999,0270,0073,'NP11') 



C
C           - - - - - - - - - - - - - - - - - - - - - -    
C  ******   READ BULLETIN PROCESSING CONTROL INFORMATION *******
C           - - - - - - - - - - - - - - - - - - - - - - 
C                             \ /
C
       CALL SETUP ( IPROC, ISETCOUNT, IO_STS, NUMSETS )
C
C  
C                - - - - - - - - - - - - - - - - -
C  ***********   P R O C E S S   B U L L E T I N S ***********
C                - - - - - - - - - - - - - - - - -
C                             \ /
C
       IDC  = IO_STS(6)
       IN   = 0
       DO IS = 1, NUMSETS
         NFILE  = IPROC (IS,1)
         NAREAS = IPROC (IS,2)
         IAREA1 = IPROC (IS,3)
         NHEMS  = IPROC (IS,4)
         IF (ISETCOUNT(IS) .EQ. NAREAS) THEN
C
           BDATA2 = 0.  ! Initialize Global Data Array
           DO NA = IAREA1, IAREA1 + NAREAS - 1
             IN   =  IN + 1
             BDATA1 = 0.  !  Initialize Unpacked Bulletin Data
             CALL GETBUL ( BDATA1, NFILE, IN, PDS, KGDS, IO_STS)
             IF (IO_STS(10) .EQ. 0) THEN  ! No Unpacking Errors
               IF (IDCNTR .EQ. 'ECMF') THEN
                 CALL FORMGLBE (BDATA1, NA, IAREA1, BDATA2, NPTS, GRDNO)
               ELSEIF (IDCNTR .EQ. 'EGRR') THEN
                 CALL FORMGLBU (BDATA1, NA, IAREA1, BDATA2, NPTS, GRDNO)
               ENDIF
             ENDIF
           END DO
C
           IF ( IS .EQ. NUMSETS) THEN
             MORBUL = .FALSE.
           ENDIF
          IF (NHEMS .EQ. 2 .OR. IDCNTR .EQ. 'ECMF' ) THEN
           CALL SAVBUL (BDATA2, NPTS, GRDNO, MORBUL, NFILE, PDS, KGDS
     &                 , JBULS)
          ENDIF
C
         ELSE
           MAREAS = NAREAS - ISETCOUNT(IS)
           PRINT *, ' *** Missing ',MAREAS,' areas in bulletin set *** '
           IN   =  IN + NAREAS
         ENDIF
       END DO
C
C           - - - - - - - - - - - - - - - - - -
C  *******  PRINT SUMMARY OF PROCESSED BULLEINS  *******
C           - - - - - - - - - - - - - - - - - -
C                          \ /
C
       CALL PRTSUM (IO_STS, JBULS, MSGX, ISTOP)
C
C
C.........  PRINT SUM MSGS TO LOG .........
C
       CALL W3TAGE('UKMET_MKGRB25') 
       IF (ISTOP .EQ. 0) THEN
         STOP
       ELSE     ! Something went wrong
         PRINT *, ' '
         PRINT *, '****  ', MSGX, '  ****'
         IF (ISTOP .EQ. 30) THEN
           STOP 30
         ELSEIF (ISTOP .EQ. 40) THEN
           STOP 40
         ENDIF
       ENDIF
C
      END
