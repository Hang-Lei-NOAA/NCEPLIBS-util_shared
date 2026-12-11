C
C$$$  SUBPROGRAM DOCUMENTATION BLOCK
C                .      .    .                                       .
C SUBPROGRAM: SORT_BULLS     CREATES SORTED INDEX OF GRID ORDERED SETS
C   PRGMMR: BOSTELMAN        ORG: W/NMC42    DATE: 95-02-21
C
C ABSTRACT: Creates a relative index which points to the location of
C           grid-ordered sets in the original PDS List, V1. Full sets
C           sorted first, followed by any partial sets. This sort is
C           necessary since the input PDS list, for the most part,
C           doesn't respect order needed for efficient processing of
C           the GRIB bulletins.
C
C PROGRAM HISTORY LOG:
C   95-02-21  W BOSTELMAN - ORIGINATOR
C
C USAGE:    CALL  SORT_BULLS (V1, NN, INDEXPDS, NFULL, NFULLW)
C   INPUT ARGUMENT LIST:
C     V1       - C*28, Input PDS List
C     NN       - I*4,  Number of data records
C   OUTPUT ARGUMENT LIST:
C     INDEXPDS - I*4,  Sorted relative index
C     NFULL    - I*4,  Number of full non-wind sets found
C     NFULLW   - I*4,  Number of full wind sets found
C
C ATTRIBUTES:
C   LANGUAGE: FORTRAN 77
C   MACHINE:  NAS
C
C$$$
C
        SUBROUTINE SORT_BULLS (V1, NN, INDEXPDS, NFULL, NFULLW)
C
          PARAMETER  (MAXRECS = 2000, LENPDSL= 11, IGRID1 = 37,IGRDS =8,
     &                IGRDS2 = IGRDS + IGRDS, LENPDSG = LENPDSL - 1,
     &                IBYTES = LENPDSL * MAXRECS)
          CHARACTER*1         TYPEU,   TYPEV
          CHARACTER*(LENPDSL) PDSLIST (MAXRECS), PDSGEN (MAXRECS)
          CHARACTER*(LENPDSL) PDSGENX
          CHARACTER*(*)       V1(*)
          CHARACTER*(IBYTES)  PDSL, PDSG
C
          INTEGER     INDEXPDS (MAXRECS), INDEX_TWO (MAXRECS,2)
          INTEGER     INDEXWK  (IGRDS2)
          INTEGER     NFULL, NFULLW
C
          LOGICAL*4   WIND
C
          DATA        INDEX_TWO/ MAXRECS*0, MAXRECS*0 /
C
          EQUIVALENCE (PDSLIST(1), PDSL), (PDSGEN(1), PDSG)
          SAVE
C
C ..... Construct 11 byte PDS List to describe data records.
C ..... Then create a generic PDS sort index.
C
          JJ     = 0
          NFULL  = 0
          NFULLW = 0
          NPARTIAL = 0
          TYPEU = CHAR(33)  ! U Wind ID
          TYPEV = CHAR(34)  ! V Wind ID
C
          DO I = 1,NN
            INDEX_TWO(I,1) = 0
            INDEX_TWO(I,2) = 0
            PDSLIST(I) = V1(I)(9:12) // V1(I)(18:23) // V1(I)(7:7)
            IF ( PDSLIST(I)(1:1) .NE. TYPEV) THEN !Skip V's
              IF ( MOVA2I(PDSLIST(I)(LENPDSL:LENPDSL)).EQ. IGRID1) THEN
                JJ = JJ + 1
                PDSGEN(JJ) = PDSLIST(I)(1:LENPDSG)
              ENDIF
            ENDIF
          END DO
          IF (JJ .EQ. 0) THEN
            PDSGEN(1) = PDSLIST(1)(1:LENPDSG)
            JJ = 1
          ENDIF
          JGEN = JJ
          DO I = 1, NN     ! Check for partial sets to add to index
            IF ( PDSLIST(I)(1:1) .NE. TYPEV) THEN !Skip V's
              IFIND =INDEX (PDSG(1:JGEN*LENPDSL), PDSLIST(I)(1:LENPDSG))
              IF (IFIND .EQ. 0) THEN ! Add new entry
                JGEN = JGEN + 1
                PDSGEN(JGEN) = PDSLIST(I)(1:LENPDSG)
              ENDIF
            ENDIF
          END DO
C
C ...... Sort original PDS into indexes containing full and partial
C ...... sets, reordering by increasing grid no. when necessary for
C ...... proper sequencing of sets.
C
          JC = 0
          JI = 0
          IGRID = IGRID1 - 1
          DO J = 1, JGEN
            IGRDSX  = IGRDS
            NUMGRDS = 0
            PDSGENX = PDSGEN (J)(1:LENPDSL)
            WIND = .FALSE.
            DO IG = 1, IGRDS2
              INDEXWK(IG)  = 0
            END DO
C
            DO KT = 1, 2
              IF (KT .EQ. 1  .OR. WIND) THEN
                DO JG = 1, IGRDS
                  IFIND = INDEX (PDSL, PDSGENX (1:LENPDSG)
     &                           //CHAR(IGRID+JG))
                  IF (IFIND. GT. 0) THEN
                    NUMGRDS = NUMGRDS + 1
                    INDEXWK(NUMGRDS)  = (IFIND - 1) / LENPDSL + 1
                  ENDIF
                END DO
                IF (PDSGENX(1:1) .EQ. TYPEU) THEN ! Do V's on KT = 2
                  IGRDSX = IGRDS2
                  PDSGENX(1:1) = TYPEV
                  WIND = .TRUE.
                ENDIF
              ENDIF
            END DO
            IF (NUMGRDS .GT. 0) THEN
              IF (NUMGRDS .EQ. IGRDSX) THEN ! Point to full set index
C ............  Check for V Winds, save total separately.
                IF (PDSGENX(1:1) .EQ. TYPEV) NFULLW = NFULLW + 1
                JACCUM = JC
                KX = 1
                JC = JC + NUMGRDS
              ELSEIF (NUMGRDS .LT. IGRDSX) THEN ! Point to partial index
                NPARTIAL = NPARTIAL + 1   ! Total of partial sets
                JACCUM = JI
                KX = 2
                JI = JI + NUMGRDS
              ENDIF
              DO IG = 1, NUMGRDS ! Store relative position into index
                JACCUM = JACCUM + 1
                INDEX_TWO(JACCUM, KX) = INDEXWK(IG)
              END DO
            ELSE
              PRINT *, 'No Grids found for PDS specified.'
            ENDIF
          END DO
C
C ...... Recombine separate indexes into one. Full sets go first.
C
          JR = 0
          JN = JC
          DO K = 1, 2
            IF (JN .GT. 0) THEN
              DO J = 1, JN
                INDEXPDS(JR + J) = INDEX_TWO(J,K)
              END DO
            ENDIF
            JR = JR + JC
            JN = JI
          END DO
          NFULL = JC / IGRDS - NFULLW * 2
C
C ...... Print results of the PDS sort.
C
          IF (JC .EQ. 0 .AND. JI .EQ. 0) THEN
            PRINT *, 'Sort failed on ',NN,' records'
          ELSE IF (JC .EQ. 0) THEN
            PRINT *, '*** No full sets found ***  '
            PRINT *, 'Sorted  ',JI,' bulletins in ',NPARTIAL,
     &               ' partial sets'
          ELSE IF (JC .GT. 0) THEN
            PRINT *, 'Sorted ',NFULL,' full sets, ',NFULLW,' full wind',
     &      ' sets,  and ',NPARTIAL,' partial sets'
          ENDIF
          RETURN
        END
