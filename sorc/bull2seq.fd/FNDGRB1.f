C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C
C SUBPROGRAM:    FNDGRB1     LOCATES GRIB ED. 1 BULLETINS
C   PRGMMR: BOSTELMAN        ORG: NP11    DATE: 96-07-24
C
C ABSTRACT: SEARCHES GRIB INPUT FILE FOR BULLETINS. WHEN ONE IS FOUND
C           IT IS COMPARED TO THE HEADER LIST, AND IF A MATCH IS MADE
C           THE BULLETIN IS EXTRACTED FOR OUTPUT.
C
C PROGRAM HISTORY LOG:
C   96-07-24  W. BOSTELMAN  - Originator
C
C USAGE     CALL FNDGRB1 (IBUF, KBYTES, HDRINV, HDRLIST, IDCNTR, INDATE
C                        , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
C   INPUT ARGUMENT LIST:
C     IBUF     - INTEGER,   entire GRIB bulletin file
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
      SUBROUTINE FNDGRB1 (IBUF, KBYTES, HDRINV, HDRLIST, IDCNTR, INDATE
     &                   , NUMHDRS, IBSTART, IBEND, IN, MOREDATA)
C
      PARAMETER    (MXHDRS = 7000, NRECS = 2000, LENHDR = 21)
C
      CHARACTER *1  IBUF(*)
      CHARACTER *4  GRIB
      CHARACTER *4  INDATE
      CHARACTER *4  IDCNTR
      CHARACTER *5  GRIB01
      CHARACTER *6  HDRLIST(MXHDRS)
      CHARACTER *21 WMOHDRX
      CHARACTER *21 WMOHDR(MXHDRS)
C
      INTEGER       RCBYTEX, RCBYTE(MXHDRS)
      INTEGER       ISTART(MXHDRS)
C
      LOGICAL       FOUND, INIT, MOREDATA
      LOGICAL       HDRINV(MXHDRS)
C
      DATA          GRIB /'GRIB'/
      DATA          INIT /.TRUE./
C
      SAVE
C
       IF (INIT) THEN
         GRIB01 = GRIB // CHAR(1)
         JSTART = 1
         KEND   = KBYTES - 7
         LENHDRM1 = LENHDR - 1
         LENHDRP1 = LENHDR + 1
         NN    = 0
         INIT  = .FALSE.
       ENDIF
C
       FOUND = .FALSE.
       DO WHILE (.NOT.FOUND .AND. MOREDATA)
         I   = JSTART
C
C .... Find beginning of GRIB record
C .... denoted by character string 'GRIB'.
C
         DO WHILE (I .LT. KBYTES .AND. IBUF(I) // IBUF(I+1) // IBUF(I+2)
     &             // IBUF(I+3) // IBUF(I+7) .NE. GRIB01)
           I = I + 1
         END DO
         IF (I .LT. KEND) THEN
C ....... Determine length of Bulletin
           LENBUL = MOVA2I(IBUF(I+4)) * 65536 + MOVA2I(IBUF(I+5)) *
     &              256 + MOVA2I(IBUF(I+6))
           DO J = 1,  LENHDR
             WMOHDRX(J:J) = IBUF(I - LENHDRP1 + J) ! Extract WMOHDR
           END DO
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
               IBSTART = I - LENHDRP1
               IBEND   = LENBUL + LENHDR
               FOUND = .TRUE.
             ENDIF
           ENDIF
C
           NN = NN + 1    ! Count of Bulletins found.
           WMOHDR(NN) = WMOHDRX
           RCBYTE(NN) = LENBUL
           ISTART(NN) = I
           JSTART  = I + LENBUL  + LENHDRM1 ! Location of next Bull.
CCC     print *,'nn,i,jstart,rcbyte(nn) = ',nn,i,jstart,rcbyte(nn)
         ELSE
           MOREDATA = .FALSE.
         ENDIF
       END DO
C
       RETURN
      END
