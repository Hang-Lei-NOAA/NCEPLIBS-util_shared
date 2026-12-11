C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C
C MAIN PROGRAM: UKMET_BULL2SEQ
C   PRGMMR: BOSTELMAN        ORG: NP11        DATE: 1999-09-27
C
C ABSTRACT: Extracts incoming GRIB/GRID  bulletins from Cray holding
C           files and builds seq./direct access files from which the
C           data can be accessed for processing. An input paramters list
C           which specifies the originating center, headers, and
C           run date directs the program toward this end.
C
C PROGRAM HISTORY LOG:
C   96-07-21  W.J. Bostelman - Originator
C   97-02-10  W.J. Bostelman - Added new section to 
C                              process JMA GRID Bulletins  
C                              similiarly to GRIB.
C   98-08-14  W.J. Bostelman - removed W3LOG calls, converted to f90,
C                              and made Y2K compliant.
C   99-01-29  W.J. Bostelman - modified to run on IBM SP 
C   99-09-03  W.J. Bostelman - changed to process UK 2.5 GRIB bulletins
C                              for grid areas S-Z, hrs 72, 96, 120, 144.
C 2013-01-08  Boi Vuong      - change variable XLFUNIT to ENVVAR
C                            -chnaged filename to character*80
C
C USAGE:
C   INPUT FILES:
C     11       -   Header list and date
C     12       -   GRIB/GRID Bulletin data
C
C   OUTPUT FILES:
C     6        -   PRINT OUTPUT (STANDARD FORTRAN OUTPUT FILE)
C     51       -   Bulletin processing parameter data
C                  in Direct Access or Sequential file(s).
C     61       -   Current bulletins from desired originating center
C
C   SUBPROGRAMS CALLED:
C     UNIQUE:    - BULSIZE, FNDGRB0, FNDGRB1, FNDGRDJ
C
C     LIBRARY:
C       W3LIB    - W3TAGB, W3TAGE
C       IBM      - STAT
C
C   EXIT STATES:
C     COND = 0    SUCCESSFUL RUN
C          = 10   Read or Open Errors On I/O FIles
C          = 15   End of file on reading Input file
C          = 20   JSTAT Error, unable to get File Length
C          = 25   GRIB INPUT FIlE TOO BIG
C          = 30   No Bulletins on Input File
C          = 40   NO BULLETINS Processed
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 90
C   MACHINE:  CRAY
C
C REMARKS:
C          Input GRIB file size has a limit of 45 million bytes.
C
C          Navy FNOC bulletins require usage of large record sizes
C          for a small part of the file  so that, for all practical
C          purposes, no uniform record size for Direct Access file
C          format was appropriate.  Therefore,  Navy GRIB is written
C          to sequential files.
C$$$
C
       PARAMETER          (MAXLEN   = 45000000)
       PARAMETER          (MXBYTES  =  5120,   MXRLSEQ  = 15360)
       PARAMETER          (MXHDRS   =  7000,   NRECS    = 2000)
       PARAMETER          (MXFILES  =    11)
       PARAMETER          (IUN1     =    11)
       PARAMETER          (IUN2     =    12)
       PARAMETER          (NOUT1    =    51)
       PARAMETER          (NOUT2    =    60)
C
C      Where MAXLEN  is the max size of a input GRIB file and
C                    accommodates files up to 35 million bytes
C            MXBYTES is the max record size for Direct Access files
C            MXRLSEQ is the max record size for Sequential Files
C            MXHDRS  is the max no. of headers to search for
C            MXFILES is the max no. of output files available
C            NRECS   is the max number of GRIB record sets to generate
C            IUN#    refers to unit numbers of input files
C            NOUT#   refers to unit numbers of output files
C
C      IBUF is set bigger than the largest GRIB file you may read.
C
       CHARACTER * 1      IBUF (MAXLEN)
       CHARACTER * 1      KBUF (MXRLSEQ)
       CHARACTER * 2      ICU
       CHARACTER * 2      NSTOP
       CHARACTER * 4      INDATE
       CHARACTER * 4      IDCNTR
       CHARACTER * 4      UKMET
       CHARACTER * 6      BULPRO_ID
       CHARACTER * 6      HDRLIST (MXHDRS)
       CHARACTER * 6      ENVVAR
       CHARACTER * 10     ACC
       CHARACTER * 10     FSIZE
       CHARACTER * 14     BULLFILE
       CHARACTER * 80     FILENAME
       CHARACTER * 21     WMOHDRX
       CHARACTER * 21     WMOHDR (MXHDRS)
       CHARACTER * 50     ERRMSG (6)
       CHARACTER * 50     ERRMSX
       CHARACTER * (MXRLSEQ)  KBUFX
C
C
       INTEGER            IBUFX
       INTEGER            IPROC (NRECS,4)
       INTEGER            ISETCOUNT (NRECS)
       INTEGER*4          JSTAT (100)
       INTEGER            K8BYTES
       INTEGER*4          MXLEN
       INTEGER            NSET (MXHDRS)
       INTEGER            RECSIZE
C       INTEGER*4          STAT
       INTEGER*4          KBYTES
C
       LOGICAL            FNOC
       LOGICAL            HDRINV (MXHDRS)
       LOGICAL            MOREDATA
       LOGICAL            NO_IOERR
C
       EQUIVALENCE        (IBUFX, IBUF(1))  ! ASSURES PROPER ALIGNMENT
       EQUIVALENCE        (KBUFX, KBUF(1))
C
       SAVE
C
       DATA  FNOC    /.FALSE./
       DATA  UKMET   / '    '/
       DATA  HDRLIST / MXHDRS* '      '/
       DATA  BULLFILE/'grbulls       '/
       DATA  MOREDATA/.TRUE.   /
       DATA  IDCNTR /'    '/,  INDATE /'    '/,  NUMHDRS / 0/
       DATA  ERRMSG(1) /' READ or OPEN Errors on Input/Output Files :'/
       DATA  ERRMSG(2) /' On READ, EOF Detected on Input file       :'/
       DATA  ERRMSG(3) /' JSTAT Error, Unable to get File Length    :'/
       DATA  ERRMSG(4) /' No GRIB Records Found on Input File       :'/
       DATA  ERRMSG(5) /' No GRIB Bulletins Processed for this run  :'/
       DATA  ERRMSG(6) /' GRIB INPUT FILE IS TOO BIG FOR PROGRAM    :'/
C
C***********************************************************************
C
      CALL W3TAGB('UKMET_BULL2SEQ',1999,0270,0067,'NP11') 

C
       ERRMSX    = ' '
       IRECS     = 0
       ISTOP     = 0
       MXLEN     = MAXLEN
       NTOTLR    = 0
       NO_IOERR  = .TRUE.
C
C .... Get Header List and Header Inventory information
C
         READ (IUN1, IOSTAT=IORERR) INDATE, BULPRO_ID, IDCNTR
     &        , NUMHDRS, HDRLIST, NSET
         PRINT *, ' ****   INPUT  PARAMETERS   ****'
         PRINT *, '     RUN DATE :...... ', INDATE
         PRINT *, '     BULPRO ID :..... ', BULPRO_ID
         PRINT *, '     ORIG. CENTER :.. ', IDCNTR
         PRINT *, '     NO. OF HEADERS : ', NUMHDRS
         PRINT *, ' *******************************'
C
         IF (BULPRO_ID(1:6) .EQ. 'mtybul') THEN  ! TEST FOR NAVY GRIB
           FNOC = .TRUE.
         ELSEIF (BULPRO_ID(1:4) .EQ. 'uk25') THEN
           UKMET = 'GRB2'
         ELSEIF (BULPRO_ID(1:6) .EQ. 'ukwafs') THEN
           UKMET = 'GRB1'
         ENDIF
C
         IF (IORERR .NE. 0) THEN
           NO_IOERR = .FALSE.
           IF (IORERR .GT. 0) THEN
             PRINT *, ' ***  READ ERROR DETECTED ON UNIT ', IUN1,'  ***'
             ERRMSX = ERRMSG(1)
             ISTOP  =  10
             NSTOP  = '10'
           ELSE
             PRINT *,' ****  No data on file, EOF DETECTED ON UNIT ',
     &              IUN1,'  ****'
             ERRMSX = ERRMSG(2)
             ISTOP  =  15
             NSTOP  = '15'
           ENDIF
         ENDIF
C
         READ (IUN1, IOSTAT=IORERR) NFILES, NUMSETS, IPROC
C
         IF (IORERR .NE. 0) THEN
           NO_IOERR = .FALSE.
           IF (IORERR .GT. 0) THEN
             PRINT *, ' ***  READ ERROR DETECTED ON UNIT ', IUN1,'  ***'
             ERRMSX = ERRMSG(1)
             ISTOP  =  10
             NSTOP  = '10'
           ELSE
             PRINT *,' ****  No data on file, EOF DETECTED ON UNIT ',
     &              IUN1,'  ****'
             ERRMSX = ERRMSG(2)
             ISTOP  =  15
             NSTOP  = '15'
           ENDIF
         ENDIF
C
         IF (NO_IOERR) THEN   ! Read Processing Parameters
         OPEN (UNIT=NOUT1,STATUS='OLD',
     &           FORM='UNFORMATTED',ACCESS='SEQUENTIAL',IOSTAT=MERR1)
         READ (NOUT1, IOSTAT=IORERR) ISETCOUNT, HDRINV
         IF (IORERR .NE. 0) THEN
           NO_IOERR = .FALSE.
           IF (IORERR .GT. 0) THEN
             PRINT *, ' ***  READ ERROR DETECTED ON UNIT ',NOUT1,'  ***'
             ERRMSX = ERRMSG(1)
             ISTOP  =  10
             NSTOP  = '10'
           ELSE
             PRINT *,' ****  No data on file, EOF DETECTED ON UNIT ',
     &              NOUT1,'  ****'
             ERRMSX = ERRMSG(2)
             ISTOP  =  15
             NSTOP  = '15'
           ENDIF
         ENDIF
         CLOSE  (UNIT=NOUT1)
         ENDIF
C
C .... GET FILE SIZE IN BYTES
C
         ENVVAR='FORT  '
         WRITE(ENVVAR(5:6),FMT='(I2)') IUN2
         CALL GETENV(ENVVAR,FILENAME)
         PRINT *, ' USING INPUT GRIB FILENAME =', FILENAME
         CALL FILE_SIZE (TRIM(FILENAME), MXLEN, KBYTES, IRET)
         K8BYTES = KBYTES
         IF (IRET .NE. 0 ) THEN
           NO_IOERR = .FALSE.
           ISTOP = IRET
         ENDIF
C
C -----  OPEN INPUT FILE FOR PACKED GRIB DATA
C
       IF (NO_IOERR) THEN
         OPEN (UNIT=IUN2, FILE=FILENAME,STATUS='OLD',ACCESS='DIRECT',
     &      FORM='UNFORMATTED',IOSTAT=JERR1,RECL=K8BYTES)
         IF (JERR1 .EQ. 0) THEN
C
C .....  Read the entire GRIB file into array IBUF
C
           READ  (IUN2, REC=1, IOSTAT=JERR2) (IBUF(I),I=1,K8BYTES)
           CLOSE (IUN2) ! Input GRIB File
           IF (JERR2 .NE. 0) THEN
             PRINT *,' INPUT FILE READ ERROR ON FILE = ', FILENAME
             PRINT *,' ERROR = ',JERR2
             NO_IOERR = .FALSE.
           ENDIF
         ELSE
           PRINT *,' OPEN INPUT FILE ERROR ON FILE = ', FILENAME
           PRINT *,' ERROR = ',JERR1
           NO_IOERR = .FALSE.
         END IF
C
C -----  OPEN OUTPUT FILES FOR UNPACKED GRIB DATA IN FLOATING POINT
C
         IF (NO_IOERR) THEN
           IF (UKMET .EQ. 'GRB2' .OR. IDCNTR .EQ. 'ECMF'
     &         .OR. IDCNTR .EQ. 'RJTD') THEN
             ACC     = 'DIRECT'
             RECSIZE = MXBYTES
           ELSE
             ACC     = 'SEQUENTIAL'
             RECSIZE = MXRLSEQ
           END IF
           DO I = 1, NFILES
             OPEN (UNIT=NOUT2+I,STATUS='unknown',
     &          RECL=RECSIZE,FORM='UNFORMATTED',ACCESS=ACC,IOSTAT=MERR1)
             IF (MERR1 .NE. 0) THEN
               IOUT = NOUT2+I
               PRINT *,' OPEN OUTPUT FILE ERROR ON FILE = ', IOUT
               PRINT *,' ERROR = ',MERR1
               NO_IOERR = .FALSE.
             END IF
           END DO
         END IF
C
       END IF
C
       IF (NO_IOERR) THEN
C
C  ---------  FIND  all 'GRIB' in file, save address,
C  ---------  WMOHDR, length of grib message.
C
         DO WHILE (MOREDATA)
C
           IF (IDCNTR .EQ. 'EGRR') THEN  !     Find UKMET GRIB Bulletins
            IF (UKMET .EQ. 'GRB2') THEN
             CALL FNDGRB1 (IBUF, K8BYTES, HDRINV, HDRLIST, IDCNTR,INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
            ELSEIF (UKMET .EQ. 'GRB1') THEN
             CALL FNDGRB1 (IBUF, K8BYTES, HDRINV, HDRLIST, IDCNTR,INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
            ENDIF
           ELSEIF (IDCNTR .EQ. 'ECMF') THEN  ! Find Euro Center GRIB
             CALL FNDGRB1 (IBUF, K8BYTES, HDRINV, HDRLIST, IDCNTR,INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
           ELSEIF ( FNOC) THEN  ! Find FNOC Navy GRIB
             CALL FNDGRB1 (IBUF, K8BYTES, HDRINV, HDRLIST, IDCNTR,INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
           ELSEIF (IDCNTR .EQ. 'RJTD') THEN  ! Find Japanese GRID Bulls.
             CALL FNDGRDJ (IBUF, K8BYTES, HDRINV, HDRLIST, IDCNTR,INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
           ENDIF
C
C  .... Match found, transfer Bulletin to output buffer
C
             IF (MOREDATA) THEN
              IF (IBEND .LE. RECSIZE) THEN
               KBUFX = ' ' !   Initialize output buffer
               DO IB = 1, IBEND
                 IM = IBSTART + IB
                 KBUF(IB) = IBUF(IM)
               END DO
C
               IRECS = IRECS + 1
               IS    = NSET (IN)
               NF    = IPROC (IS,1)
               NOUTX = NOUT2 + NF
               ISETCOUNT(IS) = ISETCOUNT(IS) + 1
               HDRINV(IN) = .TRUE.
               IF ( UKMET .EQ.'GRB2' .OR. IDCNTR .EQ. 'ECMF'
     &             .OR. IDCNTR .EQ. 'RJTD') THEN
                 WRITE (NOUTX,REC=IN,IOSTAT=IOWER) (KBUF(I),I=1,MXBYTES)
               ELSE   !     Use Sequential I/O
                 WRITE (NOUTX,IOSTAT=IOWER) (KBUF(I),I=1, IBEND)
               END IF
               IF (IOWER .gt. 0) then
                 PRINT *, '   Write error on Output File: ',NOUTX,
     &                    '   IOWER = ',IOWER
               ENDIF
              ELSE
                PRINT *, ' RECORD SIZE ', IBEND, ' TOO BIG'
              ENDIF
             ENDIF
C
       END DO
       DO I = 1, NFILES
         CLOSE (UNIT=NOUT2+I)
       END DO
C
       NUMRECX= IRECS ! Number of GRIB records from input list processed
       IF (NUMRECX .EQ. 0) THEN
         PRINT *,' NO BULLETINS FOUND ON INPUT FILE = ', FILENAME
         ISTOP =  30
         NSTOP = '30'
         ERRMSX = ERRMSG(4)
       ELSE
         WRITE (NOUT1) ISETCOUNT, HDRINV
       ENDIF
       ENDIF
C
       PRINT *, ' '
       PRINT *, ' ********   JOB RUN PROCESSING STATISTICS   ********'
       PRINT *, '     ',IRECS,' of ',NUMHDRS, ' ',IDCNTR,' bulletins '
     &        , 'written to output file'
       PRINT *, ' ***************************************************'
C
       CALL W3TAGE('UKMET_BULL2SEQ') 
       IF (ISTOP .EQ. 0) THEN
         STOP
       ELSE      ! Something went wrong
         PRINT *, '****  ', ERRMSX, '  ****' 
         IF (ISTOP .EQ. 10) THEN
           STOP 10
         ELSEIF (ISTOP .EQ. 15) THEN
           STOP 15
         ELSEIF (ISTOP .EQ. 20) THEN
           STOP 20
         ELSEIF (ISTOP .EQ. 30) THEN
           STOP 30
         ENDIF
       ENDIF
C
      END
