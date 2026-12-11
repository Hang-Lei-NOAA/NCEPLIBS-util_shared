      PROGRAM BULLPROI
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C
C MAIN PROGRAM: UKMET_BULLPROI
C   PRGMMR: BOSTELMAN        ORG: NP11        DATE: 1999-09-27
C
C ABSTRACT: Initializes 2 run processing control files for GRIB codes
C           by specifying run parameters: date, GRIB originating center
C           , no. of GRIB files, and bulletin header list. In addition,
C           a third file defines the file name of the GRIB data file.
C
C PROGRAM HISTORY LOG:
C   96-07-21  W.J. Bostelman - originator
C   97-04-01  M.A. Farley    - modified to correct backdate problem
C   98-08-04  W.J. Bostelman - removed W3LOG calls, converted to f90,
C                               and made Y2K compliant
C   99-01-28  W.J. Bostelman - modified to run on the IBM SP
C
C USAGE:
C   INPUT FILES:
C     11       -   Run date information from NMC DATE word
C     12       -   GRIB run parameters
C
C   OUTPUT FILES:
C     6        -   PRINT OUTPUT (STANDARD FORTRAN OUTPUT FILE)
C     51       -   Run control, file, and bulletin parameter info.
C     52       -   Bulletin processing information
C     53       -   file name of GRIB data file
C
C   SUBPROGRAMS CALLED:
C     LIBRARY:
C       W3LIB    - W3TAGB, W3TAGE
C
C   EXIT STATES:
C     COND = 0    SUCCESSFUL RUN
C          = 10   Read Error
C          = 15   Read Error, End of File
C          = 20   No Bulletin Headers read.
C$$$
C
       PARAMETER          (MXHDRS   =  7000, MXBYTES = 5120)
       PARAMETER          (NRECS    = 2000)
       PARAMETER          (IUN1     =    11, IUN2  = 12)
       PARAMETER          (NOUT1    =    51)
       PARAMETER          (NOUT2    =    52)
       PARAMETER          (NOUT3    =    53)
C
C      Where NRECS  is the max number of GRIB records on input file
C            IUN#   refers to unit numbers of input files
C            NOUT.  refers to unit numbers of output files
C
       CHARACTER *2  NSTOP
       CHARACTER *4  INDATE
       CHARACTER *4  ORGCEN
       CHARACTER *6  BULPRO_ID
       CHARACTER *6  YYYYMM
       CHARACTER *6  HDR
       CHARACTER *6  HDRLIST(MXHDRS)
       CHARACTER *17 GEOGPHY
       CHARACTER *20 AREAS
       CHARACTER *20 FHRS
       CHARACTER *27 BULLFILE
       CHARACTER *50 ERRMSG(4)
       CHARACTER *50 ERRMSX
C
       INTEGER       IPROC(NRECS,4)
       INTEGER       ISETCOUNT(NRECS)
       INTEGER       NSET(MXHDRS)
C
C
       LOGICAL       HDRINV(MXHDRS)
       LOGICAL       NO_IOERR
C
       DATA  HDRINV    / MXHDRS * .FALSE. /
       DATA  HDRLIST   / MXHDRS * '      '/
       DATA  ISETCOUNT / NRECS *0 /
       DATA  NSET      / MXHDRS *0 /
       DATA  ERRMSG(1) /' READ ERROR ON INPUT FILE                  :'/
       DATA  ERRMSG(2) /' READ ERROR - End of File  ON INPUT FILE   :'/
       DATA  ERRMSG(3) /' READ ERROR - No Headers   ON INPUT FILE   :'/
       DATA  ERRMSG(4) /'                                            '/
C
C23456789012345678901234567890123456789012345678901234567890123456789012
C
   10  FORMAT (A6,3X,A4,20X,I2)
   20  FORMAT (A6,3X,A20,A10,4X,I2,4X,A17,2X,I1)
   30  FORMAT (6X,A6,A4)
   40  FORMAT (A)
C
C      CALL W3TAGB('UKMET_BULLPROI',1999,0270,0073,'NP11')                   

C
       IH        = 0
       IPROC     = 0
       ISET      = 0
       ISTOP     = 0
       LM        = 6
       NFILE     = 0
       NSTOP     = ' '
       NO_IOERR  = .TRUE.
       NUMHDRS   = 0
C
       READ  (IUN1, 30, IOSTAT=IORERR) YYYYMM, INDATE
       IF (IORERR .NE. 0) THEN
         NO_IOERR = .FALSE.
         IF (IORERR .GT. 0) THEN
           PRINT *, ' ****  READ ERROR DETECTED ON UNIT ', IUN1,'  ****'
           ERRMSX = ERRMSG(1)
           ISTOP = 10
           NSTOP ='10'
         ELSE
           PRINT *, ' ****  No data on file, EOF DETECTED ON UNIT ',
     &              IUN1,'  ****'
           ERRMSX = ERRMSG(2)
           ISTOP = 15
           NSTOP ='15'
         ENDIF
       ENDIF
C
       READ  (IUN2, 10, IOSTAT=IORERR) BULPRO_ID, ORGCEN, NFILES
       IF (IORERR .NE. 0) THEN
         NO_IOERR = .FALSE.
         IF (IORERR .GT. 0) THEN
           PRINT *, ' ****  READ ERROR DETECTED ON UNIT ', IUN1,'  ****'
           ERRMSX = ERRMSG(1)
           ISTOP = 10
           NSTOP ='10'
         ELSE
           PRINT *, ' ****  No data on file, EOF DETECTED ON UNIT ',
     &              IUN2,'  ****'
           ERRMSX = ERRMSG(2)
           ISTOP = 15
           NSTOP ='15'
         ENDIF
       ENDIF
C
            PRINT *, ' INDATE FOR ', ORGCEN, '  = ', INDATE
          IF (NO_IOERR) THEN
C
C ........ READ ABBREV. HEADER LIST AND EXPAND TO A  COMPLETE SET
C
            DO WHILE (NFILE .LE. NFILES .AND. IORERR.GE.0)
              READ (IUN2, 20, IOSTAT=IORERR) HDR, AREAS, FHRS, IAREA1
     &             , GEOGPHY, NHEMS
              IF (IORERR .NE. 0) THEN
                NO_IOERR = .FALSE.
                IF (IORERR .GT. 0 .AND. IH .EQ. 0) THEN
                  PRINT *, ' ****  READ ERROR DETECTED ON UNIT ', IUN2,
     &                 '  WHILE READING HEADERS  **** '
                  ERRMSX = ERRMSG(1)
                  ISTOP = 10
                  NSTOP ='10'
                ELSEIF (IH .EQ. 0) THEN
                  PRINT *, ' ****  EOF DETECTED ON UNIT ',
     &              IUN2,'  WHILE READING HEADERS  ****'
                  ERRMSX = ERRMSG(2)
                  ISTOP = 15
                  NSTOP ='15'
                ENDIF
              ENDIF
              IF (NO_IOERR) THEN
                IF (HDR(1:4) .NE. 'FILE') THEN
                  NHR = INDEX (FHRS,' ') - 1
                  NAREAS = INDEX (AREAS,' ') - 1
                  IF (NAREAS.GT.0 .AND. NHR.GT.0 .AND.
     &                IH + NHR*NAREAS .LE. MXHDRS)  THEN
C
C ....... Fill in processing array information
C
                    DO J=1, NHR
                      NFILEJ = NFILE + (J-1) * INCFIL
                      ISET = ISET + 1
                      IPROC(ISET,1) = NFILEJ
                      IPROC(ISET,2) = NAREAS
                      IPROC(ISET,3) = IAREA1
                      IPROC(ISET,4) = NHEMS
C
C ....... Define the bulletin header list
C
                      DO I=1, NAREAS
                        IH = IH + 1
                        HDRLIST(IH) = HDR(1:2) // AREAS(I:I) //
     &                                FHRS(J:J)  // HDR(5:6)
                        NSET(IH) = ISET
                      END DO
                    END DO
                  ELSE
                   PRINT *, 'ERROR IN FHRS OR AREA IDS','  FHRS =',
     &                       FHRS,'  NAREAS =',NAREAS
                  ENDIF
                ELSE
                  NFILE =  (MOVA2I(HDR(5:5)) - 48)* 10
     &                   +  MOVA2I(HDR(6:6)) - 48
                  IF ( AREAS(1:4) .EQ. 'HRLY') THEN
                    INCFIL = 1
                  ELSE
                    INCFIL = 0
                  ENDIF
                ENDIF
              ENDIF
            END DO
            NUMHDRS= IH
          ENDIF
C
       NUMSETS = ISET
C
C .... Write Run Control Information to Output Files.
C
       WRITE (NOUT1,IOSTAT=IWER1) INDATE, BULPRO_ID, ORGCEN
     &                               , NUMHDRS, HDRLIST, NSET
       IF (IWER1 .NE. 0) PRINT *, ' WRITE ERROR, IWER1 = ', IWER1
C
       WRITE (NOUT1,IOSTAT=IWER2) NFILES, NUMSETS, IPROC
       IF (IWER2 .NE. 0) PRINT *, ' WRITE ERROR, IWER2 = ', IWER2
C
       WRITE (NOUT2,IOSTAT=IWER3) ISETCOUNT, HDRINV
       IF (IWER3 .NE. 0) PRINT *, ' WRITE ERROR, IWER3 = ', IWER3
C
       PRINT *, ' '
       PRINT *, ' ************     GRIB Run Information    ***********'
       PRINT *, ' Reference Date :.............', INDATE
       PRINT *, ' Bulpro ID      :.............', BULPRO_ID
       PRINT *, ' Originating Center :.........', ORGCEN
       PRINT *, ' No. of Req. Bulletins :......', NUMHDRS
       PRINT *, ' No. of GRIB Files to Create :  ', NFILES
       PRINT *, ' ****************************************************'
C
       IF (NUMHDRS .EQ. 0) THEN  ! No Bulletin Headers Found
         NSTOP = '20'
         ISTOP = 20
         ERRMSX = ERRMSG(3)
       ENDIF
C
       CALL W3TAGE('UKMET_BULLPROI') 
       PRINT *, ' '
       IF (ISTOP .EQ. 0) THEN
         STOP
       ELSE     ! Something went wrong
         PRINT *, '****  ', ERRMSX, '  ****'
         IF (ISTOP.EQ. 10) THEN
           STOP 10
         ELSEIF (ISTOP.EQ. 15) THEN
           STOP 15
         ELSEIF (ISTOP.EQ. 20) THEN
           STOP 20
         ENDIF
       ENDIF
C
      END
