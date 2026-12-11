      PROGRAM UNPMGRB1
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C
C MAIN PROGRAM: UKMET_UNPMGRB1
C   PRGMMR: BOSTELMAN        ORG: NP11        DATE: 1999-09-27
C
C ABSTRACT: Unpacks 1.25 DEG. GRIB records which were copied from a
C   VSAM file to a sequential file by IBM utility IDCAMS with REPRO
C   and then FTPed to a work station  or the CRAY. The unpacked GRIB
C   grids 37 - 44 are written to two files, one of which contains
C   only U, V wind components.  Acting as intermediate files, they
C   provide input to programs mk125flds/v which make GRIB Output of
C   grid type 45(global 1.25 degree fields).
C
C PROGRAM HISTORY LOG:
C   95-02-21  W.J. Bostelman - modified UNPMGRB1 so that the U,V
C                              Wind components are processed and
C                              then output to a separate output file.
C                              Also, added a sort routine to create
C                              a relative index which points to the
C                              locations of grid-ordered full GRIB
C                              sets.
C   95-05-24  W.J. Bostelman - added Exit Codes, removed unused code,
C                              and finalized documentation.
C   96-07-27  W.J. Bostelman - increased record size to accomodate
C                              FNOC GRIB data.
C   98-07-07  B. VUONG         REMOVED CALLS TO W3LOG AND CONVERTED TO
C                              FORTRAN 90 AND Y2K COMPLIANCE
C   99-01-13  W.J. Bostelman - modified to run on IBM SP system
C 2002-10-11  GILBERT     FOR FROST: With 64-bit addressing the
C                         file size returned from the STAT function
C                         is now in element 11 of the array, instead of 8.
C 2013-01-08  Boi Vuong      - change variable XLFUNIT to ENVVAR
C                            - changed JSTAT(11) to JSTAT(8)
C                            - chnaged filename to character*80
C
C USAGE:
C   INPUT FILES:
C     11       -   GRIB input file
C
C   OUTPUT FILES:
C     6        -   PRINT OUTPUT (STANDARD FORTRAN OUTPUT FILE)
C                  PRINTS ON SCREEN OF PC.
C     51 - 71  -   3 OR 4 WRITES FOR EACH GRIB RECORD
C     (odd no.s)   1ST (3 INTEGER WORDS) NUMBER OF BYTES IN PDS,
C                  NUMBER OF INTEGER WORDS IN KGDS, NUMBER OF
C                  OF FLOATING POINT NUMBER UNPACKED.
C                  2ND WRITE IS THE PDS
C                  3RD WRITE IS UNPACKED GDS INFORMATION FROM W3FI63
C                  IN ARRAY KGDS. NOT WRITTEN IF NO GDS.
C                  4TH IS UNPACKED FLOATING POINT GRIB DATA
C     52 - 72  -   3 OR 4 WRITES FOR EACH GRIB RECORD, IDENTICAL TO
C     (even no.s)  OUTPUT FILE #51. DESIGNED FOR U, V COMPS USAGE
C                  EXCLUSIVELY.
C     80       -   control file containing processing information
C                  for making global fields.
C
C   SUBPROGRAMS CALLED:
C     UNIQUE:    - SORT_BULLS
C
C     LIBRARY:
C       W3LIB    - W3FI63, W3FI83, XMOVEX, GBYTE, GBYTES,
C                  W3FI01, W3TAGB, W3TAGE, SBYTE
C
C   EXIT STATES:
C     COND = 0    SUCCESSFUL RUN
C          = 10   Read or Open Errors On I/O FIles
C          = 15   JSTAT Error, unable to get File Length
C          = 20   No GRIB Records on Input File
C          = 40   NO GRIB BULLETINS Processed
C$$$
C
       PARAMETER          (MAXLEN   =    35000000)
       PARAMETER          (MXSIZE   =       20000, NRECS = 2000)
       PARAMETER          (IUN1     =    11)
       PARAMETER          (IUN2     =    12)
       PARAMETER          (IUN51    =    51, IUN65 =  65, NOUTC = 80)
       PARAMETER          (LENPDSM1 =    27)
       PARAMETER          (MAXFILES =    12)
C
C      Where MXSIZE is the max size of a GRIB record
C            MAXLEN is the max size of the GRIB file
C            NRECS  is the max number of GRIB records on input file
C            IUN#   refers to unit numbers of input files
C            NOUT.  refers to unit numbers of output files
C            LENP.. is the length of the GRIB PDS - 1
C
C      IBUF is set bigger than the largest GRIB file you may read.
C
       CHARACTER * 1      IBUF  (MAXLEN)
       CHARACTER * 1      IBUFW (6004)
       CHARACTER * 1      IPDS  (24)
       CHARACTER * 1      MSGA  (MXSIZE)
       CHARACTER * 1      PDS   (100)
       CHARACTER * 1      TYPEPARMU, TYPEPARMV
       CHARACTER * 2      ICU
       CHARACTER * 2      NSTOP
       CHARACTER * 4      ORGCEN
       CHARACTER * 5      GRIB01
       CHARACTER * 6      BULPRO_ID
       CHARACTER * 6      ENVVAR
       CHARACTER * 80     FILENAME
       CHARACTER * 28     V1 (NRECS)
       CHARACTER * 50     ERRMSG(4)
       CHARACTER * 50     ERRMSX
C
       INTEGER            KPTR   (20)
       INTEGER            KPDS   (100)
       INTEGER            KGDS   (200)
       INTEGER            NERR   (4)
       INTEGER            K8BYTES
       INTEGER            NFILES
       INTEGER            INDEXX (NRECS)
       INTEGER            ISTART (NRECS)
       INTEGER            RCBYTE (NRECS)
       INTEGER            NFULL (MAXFILES), NFULLW (MAXFILES)
       INTEGER            NUMREC (MAXFILES)
c
       INTEGER *4         JSTAT  (12)
       INTEGER *4         KBYTES, MXLEN
       INTEGER *4         STAT
C
       LOGICAL            KBMS (MXSIZE)
       LOGICAL            NO_IOERR
C
       REAL               FLD  (MXSIZE)
C
       NAMELIST /OUTPARMS/  NUMREC , NFULL   , NFULLW, NFILES
C
       SAVE
C
       DATA  INDEXX  / NRECS * 0     /
       DATA  KGDS    / 200   * 0     /
       DATA  KPDS    / 100   * 0     /
       DATA  KPTR    / 20    * 0     /
       DATA  NERR    / 4     * 0     /
       DATA  NUMREC  / MAXFILES* 0     /
       DATA  NFULL   / MAXFILES* 0     /
       DATA  NFULLW  / MAXFILES* 0     /
       DATA  FORT / 'FORT' /
C
       DATA  ERRMSG(1) /' READ or OPEN Errors on Input/Output Files :'/
       DATA  ERRMSG(2) /' STAT Error, Unable to get File Length     :'/
       DATA  ERRMSG(3) /' No GRIB Records Found on Input File       :'/
       DATA  ERRMSG(4) /' No GRIB Bulletins Processed for this run  :'/
C
C***********************************************************************
C
   10  FORMAT (A6,3X,A4,20X,I2)
      CALL W3TAGB('UKMET_UNPMGRB1',1999,0270,0075,'NP11') 
C
       ERRMSX    = ' '
       GRIB01    = 'GRIB'// CHAR(1)
       ISTOP     = 0
       MXLEN     = MAXLEN
       NTOTLR    = 0
       NO_IOERR  = .TRUE.
       TYPEPARMU = CHAR(33)
       TYPEPARMV = CHAR(34)
C
C        CALL FUNCTION STAT TO FIND NUMBER OF BYTES IN FILE
C        WORD 8 OF ARRAY JSTAT HAS THE NUMBER OF BYTES IN FILE
C        IF YOUR COMPUTER DOES NOT HAVE THE C FUNCTION STAT
C        COMMENT OUT THE NEXT 7 LINES
C
       READ (IUN1, 10, IOSTAT=IORERR) BULPRO_ID, ORGCEN, MFILES
       IF (IORERR .NE. 0) THEN
         PRINT *,'INPUT FILE READ ERROR ON  UNIT ',IUN1
         PRINT *,'ERROR = ',IORERR
         NO_IOERR = .FALSE.
       ENDIF
C
       IF (NO_IOERR) THEN
       NFILES = MFILES
       IUN2X = IUN2  - 1
       NOUTS = IUN51 - 2
       NOUTV = NOUTS + 1
C
       DO IN = 1, NFILES
         IUN2X    = IUN2X + 1
         NOUTS    = NOUTS + 2
         NOUTV    = NOUTV + 2
         NO_IOERR = .TRUE.
         JSTART = 1
         NN     = 0
         NREC   = 0
         NREC1  = 0
         NREC2  = 0
         FILENAME = ' '
C
C .... GET FILE SIZE IN BYTES
C
C ..... First add Unit no. to FORT
C
         PRINT *,' '
         ENVVAR='FORT  '
         WRITE(ENVVAR(5:6),FMT='(I2)') IUN2X
         CALL GETENV(ENVVAR,FILENAME)
         IF (STAT (TRIM(FILENAME), JSTAT) .EQ. 0) THEN  !GET FILE SIZE
           IERR = 0
           K8BYTES = JSTAT(8)
           PRINT *,'  File ',IN,', ',FILENAME,', contained ',K8BYTES,
     &             ' bytes'
         ELSE 
           PRINT *,' ERROR IN FUNCTION STAT GETTING FILE INFO'
           PRINT *,' File ',IN,', Bulletin data filename = ', FILENAME
           PRINT *,' jstat = ', JSTAT(11)
           IERR = STAT (TRIM(FILENAME)//'\0', JSTAT)
           PRINT *,' ierr = ', IERR
           ISTOP = 15
           NSTOP = '15'
           ERRMSX = ERRMSG(2)
           NO_IOERR = .FALSE.
         ENDIF
C
C -----  OPEN INPUT FILE FOR PACKED GRIB DATA
C
       IF (NO_IOERR) THEN
         OPEN (UNIT=IUN2X,FILE=FILENAME,STATUS='OLD',ACCESS='DIRECT',
     &      FORM='UNFORMATTED',IOSTAT=JERR1,RECL=K8BYTES)
         IF (JERR1.EQ.0) THEN
C
C .....  Read the entire GRIB file into array IBUF
C
           READ  (IUN2X, REC=1, IOSTAT=JERR2) (IBUF(I),I=1,K8BYTES)
           CLOSE (IUN2X) ! Input GRIB File
           IF (JERR2 .NE. 0) THEN
             PRINT *,'INPUT FILE READ ERROR ON FILE = ', FILENAME
             PRINT *,'ERROR = ',JERR2
             NO_IOERR = .FALSE.
           ENDIF
         ELSE
           PRINT *,'OPEN INPUT FILE ERROR ON FILE = ', FILENAME
           PRINT *,'ERROR = ',JERR1
           NO_IOERR = .FALSE.
         END IF
C
C -----  OPEN OUTPUT FILES FOR UNPACKED GRIB DATA IN FLOATING POINT
C
         IF (NO_IOERR) THEN
           OPEN (UNIT=NOUTS,STATUS='unknown',
     &           FORM='UNFORMATTED',ACCESS='SEQUENTIAL',IOSTAT=MERR1)
           IF (MERR1.NE.0) THEN
             PRINT *,'OPEN OUTPUT FILE ERROR ON FILE = ', NOUTS
             PRINT *,'ERROR = ',MERR1
             NO_IOERR = .FALSE.
           END IF
         END IF
C
         IF (NO_IOERR) THEN
           OPEN (UNIT=NOUTV,STATUS='UNKNOWN',
     &           FORM='UNFORMATTED',ACCESS='SEQUENTIAL',IOSTAT=MERR2)
           IF (MERR2.NE.0) THEN
             PRINT *,'OPEN OUTPUT FILE ERROR ON FILE = ', NOUTV
             PRINT *,'ERROR = ',MERR2
             CLOSE (UNIT=NOUTS)  ! Move on to next Input File
             NO_IOERR = .FALSE.
           END IF
         END IF
       END IF
C
       IF (NO_IOERR) THEN
C
C  ---------  FIND  all 'GRIB' in file, save address
C  ---------  PDS, length of grib message.
C
       DO I = JSTART, K8BYTES
C ...... Find beginning of GRIB record
C ...... denoted by character string 'GRIB'.
         IF (IBUF(I) // IBUF(I+1) // IBUF(I+2) // IBUF(I+3)
     &                            // IBUF(I+7) .EQ. GRIB01)  THEN
           NN = NN + 1
           DO J = I, I + LENPDSM1
             V1(NN)(J-I+1:J-I+1) = IBUF(J+8) ! Extract PDS from IBUF
           END DO
C
           RCBYTE(NN) = MOVA2I(IBUF(I+4)) * 65536 + MOVA2I(IBUF(I+5)) *
     &                  256 + MOVA2I(IBUF(I+6))
           JSTART     = I + RCBYTE(NN)
           ISTART(NN) = I
CCC        print *,'nn,i,jstart,rcbyte(nn) = ',nn,i,jstart,rcbyte(nn)
         ENDIF
       END DO
       NUMRECX= NN ! Number of GRIB records found on Input file.
       IF (NUMRECX .EQ. 0) THEN
         PRINT *,'NO GRIB BULLETINS FOUND ON INPUT FILE = ', FILENAME
         ISTOPX = 20
         IF (ISTOPX .GT. ISTOP) THEN  ! SET EXIT CODE
           ISTOP = ISTOPX
           ERRMSX = ERRMSG(3)
         ENDIF
       ELSE
C
C   -------- Sort Out Complete 8-Bulletin Sets
C
       CALL SORT_BULLS (V1, NUMRECX, INDEXX, NFULLX, NFULLWX)
       NFULL(IN) = NFULLX
       NFULLW(IN)= NFULLWX
       NUMREC(IN)= NUMRECX
C
       PRINT *,'NUMBER OF GRIB RECORDS IN FILE = ',NUMRECX
C
C   -------- Read and Unpack all GRIB Records in the File.
C
       DO K =1,NUMRECX
         MBYTES = RCBYTE(INDEXX(K))
         KSTART = ISTART(INDEXX(K))
C
C ---------- Move GRIB record into MSGA for Unpacking.
C
         CALL XMOVEX (MSGA, IBUF(KSTART), MBYTES)
C
C ---------- Unpack GRIB record.
C
         CALL W3FI63(MSGA,KPDS,KGDS,KBMS,FLD,KPTR,KRET)
CCC      print *,' '
CCC      PRINT *,'KPTR = ',KPTR
CCC      PRINT *,'KPDS = ',(KPDS(J),J=1,KPTR(3))
         LENKGDS = 0
C
C ---------- Test for Presence of GDS
C
         IF (KPTR(4).NE.0) THEN
           IF (KPTR(4).LE.52) THEN
CCC          PRINT *,'KGDS = ',(KGDS(J),J=1,20)
             LENKGDS = 20
           ELSE
             LENKGDS = (KPTR(4) - (KGDS(20) - 1)) / 2 + 21
CCC          PRINT *,'LENKGDS = ', LENKGDS
CCC          PRINT *,'KGDS = ',(KGDS(J),J=1,LENKGDS)
           END IF
         END IF
C
C ---------- Test Return Code from Unpacker.
C
         IF (KRET.EQ.0) THEN ! Output the processed record
C
C ......  KPTR(10) HAS THE NUMBER OF F.P. NUMBERS IN UNPACKED GRID
C ......  KPTR(9) HAS START LOCATION IN ARRAY MSGA OF NAME 'GRIB'
C
           NWORDS  = KPTR(10)
           NSTART  = KPTR(9) / 8
           IGRIBL  = KPTR(2)
           IPDSL   = KPTR(3)
           DO J = 1,IPDSL
             PDS(J) = MSGA(NSTART+IGRIBL+J)
           END DO
C
C ******  Determine which Output File to use.
C ******  If Winds change Output file to NOUTV.
C
           IF (PDS(9) .NE. TYPEPARMU .AND. PDS(9) .NE. TYPEPARMV) THEN
             NOUT   = NOUTS ! Default Output file for non-winds
             NREC1  = NREC1 + 1
           ELSE
             NOUT   = NOUTV ! Output file for winds
             NREC2  = NREC2 + 1
           ENDIF
CCC          print *,'nstart, nwords  = ',nstart, nwords
C
C         FOR EACH GRIB RECORD, WRITE 3 OR 4 RECORDS TO UNIT 51 OR 52
C
C             1ST RECORD CONTAINS 3 INTEGER WORDS,
C                      1. LENGTH OF PDS IN BYTES
C                      2. No. OF WORDS IN KGDS
C                      3. No. OF UNPACKED FLOATING POINT NUMBERS
C                         IN THE GRIB RECORD
C             2ND RECORD CONTAINS THE PDS
C             3RD RECORD CONTAINS THE KGDS ARRAY WITH UNPACKD GDS INFO.
C             4TH RECORD CONTAINS UNPACKED GRIB FLOATING POINT NUMBERS
C
           WRITE (NOUT, IOSTAT=NERR(1)) IPDSL, LENKGDS, NWORDS
           WRITE (NOUT, IOSTAT=NERR(2)) (PDS(JJ),JJ=1,IPDSL)
           IF (LENKGDS.NE.0)
     &       WRITE (NOUT,IOSTAT=NERR(3)) (KGDS(JJ),JJ=1,LENKGDS)
           WRITE (NOUT,IOSTAT=NERR(4)) (FLD(J),J=1,NWORDS)
           DO IE= 1, 4  ! Check for write errors
             IF (NERR(IE) .NE. 0) THEN
               PRINT *,'WRITE ERROR ON OUTPUT FILE UNIT ',NOUT
               PRINT *,'**** ERROR = ',NERR(IE)
             ENDIF
           END DO
           NREC = NREC + 1 ! Increment no. of records processed
C
         ELSE IF (KRET.NE.0) THEN  ! Errors in Unpacker
           PRINT *,'W3FI63 GRIB UNPACKER ERROR = ',KRET
         ENDIF
       END DO
C
       PRINT *,' '
       PRINT *,'Processed ',NREC, ' GRIB Records'
       PRINT *,'Wrote     ',NREC1,' GRIB Records to NOUTS file', IN
       PRINT *,'Wrote     ',NREC2,' GRIB Records to NOUTV file', IN
       PRINT *,' '
       NTOTLR =  NTOTLR + NREC
C
C -------- Write Output Control file and Close Output Files
C
       END FILE NOUTS
       CLOSE (UNIT=NOUTS)
       END FILE NOUTV
       CLOSE (UNIT=NOUTV)
       ENDIF
C
       ELSE  ! I/O error detected, proceed to next file
         PRINT *,'**** READ OR OPEN ERROR ON INPUT OR OUTPUT FILE ****'
         ISTOPX = 10
         IF (ISTOPX .GT. ISTOP) THEN   ! SET EXIT CODE
           ISTOP = ISTOPX
           ERRMSX = ERRMSG(1)
         ENDIF
       ENDIF
       END DO
       ENDIF
C
       PRINT *, ' '
       IF (NTOTLR .EQ. 0) THEN  ! SET EXIT CODE
         PRINT *,'****  No GRIB Records Processed!!  ****'
         ISTOPX = 40
         IF (ISTOPX .GT. ISTOP) THEN
           ISTOP = ISTOPX
           ERRMSX = ERRMSG(4)
         ENDIF
       ENDIF
C
       WRITE (NOUTC, OUTPARMS)  !  JCDATA for mk125fls/ mk125flw
       WRITE (*,     OUTPARMS)
C
      CALL W3TAGE('UKMET_UNPMGRB1') 
      IF (ISTOP .EQ. 0) THEN
        STOP
      ELSE   ! Something went wrong, print error message
        PRINT *, ' ' 
        PRINT *, '****  ', ERRMSX, '  ****'
        IF (ISTOP .EQ. 10) THEN
          STOP 10
        ELSEIF (ISTOP .EQ. 15) THEN
          STOP 15
        ELSEIF (ISTOP .EQ. 20) THEN
          STOP 20
        ELSEIF (ISTOP .EQ. 40) THEN
          STOP 40
        ENDIF
      ENDIF
C
      END
