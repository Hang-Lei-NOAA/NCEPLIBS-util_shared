C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C
C SUBPROGRAM:    FNDGRDJ     LOCATES GRID BULLETINS
C   PRGMMR: BOSTELMAN        ORG: NP11    DATE: 96-07-24
C
C ABSTRACT: SEARCHES GRID INPUT FILE FOR BULLETINS. WHEN ONE IS FOUND
C           IT IS COMPARED TO THE HEADER LIST, AND IF A MATCH IS MADE
C           THE BULLETIN IS EXTRACTED FOR OUTPUT.
C
C PROGRAM HISTORY LOG:
C   96-07-24  W. BOSTELMAN   - Originator
C
C USAGE     CALL FNDGRDJ (IBUF, KBYTES, HDRINV, HDRLIST, IDCNTR, INDATE
C                        , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
C   INPUT ARGUMENT LIST:
C     IBUF     - INTEGER,   entire GRID bulletin file
C     KBYTES   - INTEGER,   length of file
C     HDRINV   - LOGICAL,   inventory record of bulletins found
C     HDRLIST  - CHARACTER, bulletin header list
C     IDCNTR   - CHARACTER, originating center I.D.
C     INDATE   - CHARACTER, run date
C     NUMHDRS  - INTEGER,   no. of headers in HDRLIST
C
C   OUTPUT ARGUMENT LIST:
C     IBSTART  - INTEGER,   start position within IBUF of bulletin
C     IBEND    - INTEGER,   end   position within IBUF of bulletin
C     IN       - INTEGER,   record no. in output file for direct access
C     MOREDATA - LOGICAL,   data availablity status after search
C
C   SUBPROGRAMS CALLED:
C     LIBRARY:  NONE
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  CRAY
C
C$$$
C
      SUBROUTINE FNDGRDJ (IBUF, KBYTES, HDRINV, HDRLIST, IDCNTR, INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
C
      PARAMETER    (MXHDRS = 7000, NRECS = 2000, LENHDR = 21)
C
      CHARACTER *1  IBUF(*)
      CHARACTER *3  ENDBULL
      CHARACTER *4  INDATE
      CHARACTER *4  IDCNTR
      CHARACTER *5  GRID
      CHARACTER *6  HDRLIST(MXHDRS)
      CHARACTER *21 WMOHDRX
      CHARACTER *21 WMOHDR(MXHDRS)
C
      INTEGER       RCBYTEX, RCBYTE(MXHDRS)
      INTEGER       ISTART(MXHDRS)
      INTEGER       LENBUL(18)
C
      LOGICAL       FOUND, INIT, MOREDATA
      LOGICAL       HDRINV(MXHDRS)
C
      DATA          GRID /'GRID '/
      DATA          INIT /.TRUE./
      DATA          LENBUL / 12 * 2826, 906, 4 * 1546, 906/
C
      SAVE
C
       IF (INIT) THEN
         ENDBULL = CHAR(55) // CHAR(55) // CHAR(55) !  ASCII 777
         JSTART = 1
         KEND   = KBYTES
         LENHDRM1 = LENHDR - 1
         LENHDRP1 = LENHDR + 1
         NN     = 0
         INIT  = .FALSE.
       ENDIF
C
       FOUND = .FALSE.
       DO WHILE (.NOT.FOUND .AND. MOREDATA)
         I   = JSTART
C
C .... Find beginning of GRID record
C .... denoted by character string 'GRID'.
C
         DO WHILE (I .LT. KBYTES .AND. IBUF(I) // IBUF(I+1) // IBUF(I+2)
     &             // IBUF(I+3) // IBUF(I+4) .NE. GRID)
           I = I + 1
         END DO
         IF (I .LT. KEND) THEN
           IS = I
           DO J = 1,  LENHDR
             WMOHDRX(J:J) = IBUF(I - LENHDRP1 + J) ! Extract WMOHDR
           END DO
           IAREA = INDEX ('ABCDEFGHIJKLMNOPQR', WMOHDRX(3:3))
           IF (IAREA .GT. 0) THEN
             LENBULX = LENBUL(IAREA)
           ELSE
             PRINT *, ' *** Undefined Grid Area *** '
             LENBULX = 0
           ENDIF
C
C .... Check for match on Originating Center and run Date.
C
           IF (WMOHDRX(8:11) .EQ. IDCNTR
     &                       .AND. WMOHDRX(13:16) .EQ. INDATE) THEN
             IN  = 1     !  Compare Input Header to Header List
             DO WHILE (WMOHDRX(1:6).NE.HDRLIST(IN) .AND. IN .LE.NUMHDRS)
               IN  =  IN + 1
             END DO
             IF ( .NOT.HDRINV(IN) .AND. IN .LE. NUMHDRS) THEN
C
C ... Find End of Bulletin
               DO WHILE (I .LT. KBYTES .AND. IBUF(I) // IBUF(I+1) //
     &                   IBUF(I+2) .NE. ENDBULL)
                 I = I + 1
               END DO
               IF (I .LT. KEND) THEN
                 RCBYTEX = I + 3 - IS
                 IBSTART = IS - LENHDRP1
                 IBEND   = RCBYTEX + LENHDR
                 IF ( RCBYTEX .EQ. LENBULX) THEN
                   FOUND = .TRUE.
                 ELSE
                   PRINT *, ' Bulletin Length doesnot agree with LENBUL'
                   PRINT *, ' Length = ',RCBYTEX,', Expected =',LENBULX
                 ENDIF
               ENDIF
             ENDIF
           ENDIF
C
C .... Determine length of Bulletin
           NN = NN + 1    ! Count of Bulletins found.
           WMOHDR(NN) = WMOHDRX
           RCBYTE(NN) = RCBYTEX
           ISTART(NN) = IS
           JSTART  = IS + RCBYTEX  + LENHDRM1 ! Location of next Bull.
CCC     print *,'nn,is,jstart,rcbyte(nn) = ',nn,is,jstart,rcbyte(nn)
         ELSE
           MOREDATA = .FALSE.
         ENDIF
       END DO
C
       RETURN
      END
