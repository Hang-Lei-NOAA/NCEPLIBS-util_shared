      program mk125flw
C$$$  MAIN PROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C MAIN PROGRAM: UKMET_MK125FLW
C   PRGMMR: BOSTELMAN        ORG: NP11        DATE: 1999-09-27
C
C ABSTRACT: First use program unpkgrb1.x to unpack sets of 8
C     thinned grids 37-44. That program writes file map3744w.dat
C     with floating point numbers as input to this program mk125flw.
C     The unpacked sets are read and combined to form global grids.
C     Then, a thickening  procedure is applied to produce  1.25
C     degree grids (288 x 145).  Next the grids are reoriented to
C     grid type 45 specifications, regribbed, and written to
C     output files. Note: Only U,V wind components are processed here.
C
C PROGRAM HISTORY LOG:
C      95-03-21 W. Bostelman - Modified original version to process
c                              entire files of UK GRIB data and regrib
C      95-05-25 W. Bostelman - Modified to regrib 1.25 grids for output
C      96-07-30 W. Bostelman - Modified to make no. of files a input
C                              parameter
C      98-08-18 W. Bostelman - Removed W3LOG calls, converted to f90,
C                              and made Y2K compliant.
C      99-02-03 W. Bostelman - Modified to run on IBM SP
C
c     USAGE:
c      INPUT FILES:
c        11   - INPUT CONTROL DATA
C      12-23  - map3744w.dat, unpacked GRIB 1.25 U,V data
C
C      OUTPUT FILES:
C         6   - PRINT OUTPUT
C      51-62  - map125w.dat, thickened global 1.25 degree U,V fields
C
C     SUBPROGRAMS CALLED:
C      UNIQUE: CALCMLQC, COMB, IDSDEF, INTCOLS, INTERP, INTROWS
C             ,REGRIB, TG_LL, TG_TO_LL
C
C       LIBRARY:
C        W3LIB - W3fi69, W3fi72, W3FP11, W3TAGB, W3TAGE
C
C     EXIT STATES:
C      COND =  0, SUCCESSFUL RUN
C           = 10, Open Errors On I/O FIles
C           = 20, No 1.25 Deg Fields on Input File
C           = 40, No 1.25 Deg Fields Processed for Output
C
C     ATTRIBUTES:
C      LANGUAGE: FORTRAN 90
C      MACHINE: CRAY
C
C$$$
c
c
      PARAMETER (NPTS=3447,II=73,JJ=73)
      PARAMETER (IPTS=II*JJ)
      PARAMETER (LENQ=145)
      PARAMETER (LBROW=217,LBNPT=288,LENOUT=LBROW*LBNPT)
      PARAMETER (IUN1=11, IUN2=12, NOUT=51)
      PARAMETER (MFILES=12)
      PARAMETER (IIG=288,JJG=145)  ! Global 1.25 deg. field dims
      PARAMETER (NSIZE=IIG*JJG)    !   "      "   "    "    size
C
      real            u(NPTS,8)
      real            v(NPTS,8)
      real            cc(IPTS)
      real            uu(288,145)
      real            vv(288,145)
      real            ufield(27000)
      real            vfield(27000)
      real            udata(lenout)
      real            vdata(lenout)
      real            riwork(0:LBROW,LBNPT)
c
      CHARACTER * 1   UPDS(28,8)
      CHARACTER * 1   VPDS(28,8)
      CHARACTER * 1   UPDSX(28), VPDSX(28)
      CHARACTER * 1   KBUF(NSIZE*3)
      CHARACTER * 2   NSTOP
      CHARACTER * 50  ERRMSG(3), ERRMSX
C
      integer         interp_type
      integer         kgds(200)
      integer         ipnts(8,100)
      integer         NFILES
      integer         number(145)
      integer         output_res
      integer         valq
      integer         num(8)
      integer         numrec(mfiles), nfull(mfiles), nfullw(mfiles)
C
      LOGICAL * 1     NO_IOERR
c
      equivalence     (udata(1),uu(1,1))
      equivalence     (vdata(1),vv(1,1))
      equivalence     (upds(1,8), updsx(1)), (vpds(1,8), vpdsx(1))
c
      NAMELIST /OUTPARMS/ NUMREC, NFULL, NFULLW, NFILES
c
      DATA  ERRMSG(1) /' READ or OPEN Errors on Input/Output Files :'/
      DATA  ERRMSG(2) /' No 1.25 Degree Fields on Input File       :'/
      DATA  ERRMSG(3) /' No 1.25 Degree Fields Processed for Output:'/
C
      DATA  NO_IOERR / .TRUE. /
      data  num   /5,6,7,8,1,2,3,4/
C
C **********************************************************************
C
      CALL W3TAGB('UKMET_MK125FLW',1999,0270,0074,'NP11') 
C
      READ (IUN1, OUTPARMS) ! get GRIB set information
      WRITE(*, OUTPARMS)
      ISTOP = 0
      NTOTLR = 0            ! Total 1.25 global grids processed
      IUN2X  = IUN2 - 1
      NOUTX  = NOUT - 1
C
      DO IN = 1, NFILES  ! DO over files
        IUN2X = IUN2X + 1
        NOUTX = NOUTX + 1
        NFLDS = 0
        IF (NFULLW(IN) .GT. 0) THEN
          NFULLWX = NFULLW(IN)
c
c ....    open input file with unpacked grib records in sets of 8
c ....    of GRIB 37 to 44.
c
        OPEN (UNIT=IUN2X,STATUS='OLD',
     &        ACCESS='SEQUENTIAL',FORM='UNFORMATTED',IOSTAT=KERR)
        IF (KERR.NE.0) THEN
          NO_IOERR = .FALSE.
          PRINT *, ' ERROR OPENING GRIB WIND INPUT FILE NO. ', IN,
     &             ' UNIT =', IUN2X, ', IOSTAT = ',KERR
        ENDIF
c
c ....   open output file map125w with 8 GRIB grids 37-44 thicken
c ....    into 1 global 288 x 145 1.25 degree grid.
c
      IF (NO_IOERR) THEN
        OPEN (UNIT=NOUTX,STATUS='UNKNOWN',
     &        ACCESS='SEQUENTIAL',FORM='UNFORMATTED',IOSTAT=NERR)
        IF (NERR.NE.0) THEN
          NO_IOERR = .FALSE.
          PRINT *, ' ERROR OPENING WIND FLDS OUTPUT FILE NO. ', IN,
     &             ' UNIT =', NOUTX, ', IOSTAT = ',NERR
          CLOSE (IUN2X)
        ENDIF
      ENDIF
c
      IF ( NO_IOERR ) THEN
      DO ISET = 1, NFULLWX      ! DO over grid sets
      do np = 1,16
        no = mod(np,8)
        if (no.eq.0) no = 8
        no = num(no)
      READ (IUN2X, END=1100) LENPDS, LENKGDS, NWORDS
C     print *,'lenpds,lenkgds,nwords = ',lenpds, lenkgds,nwords
      IF (np.le.8) then
        READ (IUN2X, END=1100) (UPDS(J,NO),J=1,LENPDS)
      ELSE
        READ (IUN2X, END=1100) (VPDS(J,NO),J=1,LENPDS)
      END IF
      IF (LENKGDS.GT.0) THEN
        READ (IUN2X, END=1100) (KGDS(J),J=1,LENKGDS)
C       print *,'KGDS = '
C       print *,(KGDS(J),J=1,LENKGDS)
      END IF
      DO J = 1,73
        IPNTS(no,J) = KGDS(J+21)
      END DO
      IF (np.le.8) then
        READ (IUN2X, END=1100) (u(J,no),J=1,NWORDS)
      else
        READ (IUN2X, END=1100) (v(J,no),J=1,NWORDS)
      end if
c
cc    IF (np.le.8) then
cc      print 2, (upds(j,no),j=1,28)
cc    else
cc      print 2, (vpds(j,no),j=1,28)
cc    end if
C2    format (' pds = ',28(z2.2,1x))
      END DO       ! Over 8 piece sets
C
C     combine 8 thinned grid into global thinned u grid.
C
      valq = 73
      call comb(u(1,1),ufield,ipnts,number,valq,nrow,leng)
C
C     combine 8 thinned grid into global thinned v grid.
C
      valq = 73
      call comb(v(1,1),vfield,ipnts,number,valq,nrow,leng)
c
C     print *,'number = ',number
C     print *,'leng   = ',leng
c
      OUTPUT_RES  = 1
      INTERP_TYPE = 1
C ----------------------------------------------------------------------
C
C* 7. SET RESOLUTION OF OUTPUT GRID
C
        IINROW  = 145
C       ISIZEIN = NPOINTS
        ISIZEIN = LENG
C       PRINT*,'RESOLUTION IS ',OUTPUT_RES
        IF (OUTPUT_RES.EQ.1) THEN
          IOUTROW = 145
          IOUTCOL = 288
          IWRKROW = LBROW
          IWRKCOL = LBNPT
          RES_ROW = 1.25
          RES_COL = 1.25
        ELSEIF (OUTPUT_RES.EQ.2) THEN
          IOUTROW = 145
          IOUTCOL = 144
          IWRKROW = LBROW
          IWRKCOL = LBNPT
          RES_ROW = 1.25
          RES_COL = 2.5
        ELSEIF (OUTPUT_RES.EQ.3) THEN
          IOUTROW = 73
          IOUTCOL = 144
          IWRKROW = LBROW
          IWRKCOL = LBNPT
          RES_ROW = 2.5
          RES_COL = 2.5
        ELSEIF (OUTPUT_RES.EQ.4) THEN
          IOUTROW = 73
          IOUTCOL = 72
          IWRKROW = LBROW
          IWRKCOL = LBNPT
          RES_ROW = 2.5
          RES_COL = 5.0
        ELSE
          IERROR = 6008
          WRITE(6,'('' ERROR '',I4,'' - INVALID OUTPUT RESOLUTION '',
     *            I5)') IERROR,OUTPUT_RES
C         RETURN
        ENDIF
C       ISIZEOUT = IOUTROW * IOUTCOL
        ISIZEOUT = 62496
        IRET = 0
C
C* 8. INTERPOLATE THINNED GRID TO FULL LAT/LON GRID
C
C       PRINT*,'INTERP TYPE IS ',INTERP_TYPE
        IF (INTERP_TYPE.EQ.1) THEN
C         PRINT*,'INTERP TYPE IS TG_LL '
          CALL TG_LL_UV(IINROW,NUMBER,ISIZEIN,UFIELD,VFIELD,
     *                  IOUTROW,IOUTCOL,ISIZEOUT,IWRKROW,IWRKCOL,
     *                  UDATA,VDATA,RIWORK,IRET)
        ELSE
          IERROR = 6004
          WRITE(6,'('' ERROR '',I4,'' - INVALID INTERPOLATION TYPE '',
     *             I5)') IERROR,INTERP_TYPE
C         RETURN
        ENDIF
        IF (IRET .EQ. 0) THEN
          NFLDS = NFLDS + 2
c
c *****  write 288 * 145 1.25 degree grids into output file
c
        call regrib (uu, updsx, kbuf, itot)
        write (NOUTX) (KBUF(j),j =1, itot)
C
        call regrib (vv, vpdsx, kbuf, itot)
        write (NOUTX) (KBUF(j),j =1, itot)
        ELSE
          IERROR = 6006
          WRITE(6,'('' ERROR '',I4,'' - INTERPOLATION ROUTINE RETURNED
     *        WITH ERROR CODE '',I2)') IERROR,IRET
C         RETURN
        ENDIF
       END DO         !  Over number of full sets
 1100 continue
        NTOTLR = NTOTLR + NFLDS
        PRINT *, ' '
        PRINT *, NFLDS,'  Global 1.25 degree fields were written'
     &         ,' to output file no.', IN
        close (IUN2X)
        end file NOUTX
        rewind NOUTX
        close (NOUTX)
C
        ELSE
          PRINT *, ' '
          PRINT *,'**** OPEN ERROR ON INPUT OR OUTPUT FILE No. ',IN
     &           ,' ****'
          ISTOPX = 10
          IF (ISTOPX .GT. ISTOP) THEN   ! SET EXIT CODE
            ISTOP = ISTOPX
            ERRMSX = ERRMSG(1)
          ENDIF
        ENDIF        !  Opening File Problems
C
        ELSE
          PRINT *, ' '
          PRINT *, ' ****  No Input 1.25 Deg Grids on Input File No. '
     &           , IN, '  ****'
          ISTOPX = 20
          IF (ISTOPX .GT. ISTOP) THEN   ! SET EXIT CODE
            ISTOP = ISTOPX
            ERRMSX = ERRMSG(2)
          ENDIF
        ENDIF        !  No Input Data on File to Process
      END DO   ! Over Files
C
C ........ Done Processing all files ..............
C ........ Check for Processing Problems ..........
C
      IF (NTOTLR .EQ. 0) THEN  ! SET EXIT CODE
        PRINT *, ' '
        PRINT *,'****  No GRIB Fields Processed!!!  ****'
        ISTOPX = 40
        IF (ISTOPX .GT. ISTOP) THEN
          ISTOP = ISTOPX
          ERRMSX = ERRMSG(3)
        ENDIF
      ENDIF
C
      CALL W3TAGE('UKMET_MK125FLW')
      IF (ISTOP .EQ. 0) THEN
        STOP
      ELSE       ! Set Exit Codes - something went wrong
        PRINT *, '****  ', ERRMSX, '  ****'
        IF (ISTOP .EQ. 10) THEN
          STOP 10
        ELSEIF (ISTOP .EQ. 20) THEN
          STOP 20
        ELSEIF (ISTOP .EQ. 40) THEN
          STOP 40
        ENDIF
      ENDIF
C 
      END
