!> @file
!> @brief Write a small BUFR file for the util_shared tests.
!>
!> Usage: make_bufr <dx table file> <output BUFR file>
!>
!> Writes three subsets (year, month, temperature) in one message of
!> type NC000001 with NCEPLIBS-bufr. The DX table is embedded in the
!> output file, so debufr can decode it without external tables.
program make_bufr
  implicit none
  integer, parameter :: lunout = 11, luntab = 12
  character(len=256) :: tabfile, outfile
  real(kind=8) :: r8(3)
  integer :: i, iret

  call get_command_argument(1, tabfile)
  call get_command_argument(2, outfile)

  open(luntab, file=trim(tabfile), status='old')
  open(lunout, file=trim(outfile), form='unformatted')
  call openbf(lunout, 'OUT', luntab)
  call openmb(lunout, 'NC000001', 2024031512)
  do i = 1, 3
     r8(1) = 2024.0_8
     r8(2) = 3.0_8
     r8(3) = 270.0_8 + i
     call ufbint(lunout, r8, 3, 1, iret, 'YEAR MNTH TMDB')
     call writsb(lunout)
  end do
  call closbf(lunout)
end program make_bufr
