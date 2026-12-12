!> @file
!> @brief Write a small GRIB1 file for the util_shared tests.
!>
!> Writes one GRIB1 message (2-m temperature on a 3x2 lat-lon grid,
!> grid id 3, 2024-03-15 12Z) to the file named on the command line,
!> using w3emc PUTGB and bacio.
program make_grib1
  implicit none
  integer, parameter :: nx = 3, ny = 2
  integer :: kpds(200), kgds(200), iret
  logical(kind=1) :: lb(nx*ny)
  real :: f(nx*ny)
  character(len=256) :: fname
  integer :: i

  call get_command_argument(1, fname)
  if (len_trim(fname) == 0) fname = 'test.grib1'

  kpds = 0
  kpds(1) = 7       ! NCEP
  kpds(2) = 96      ! GFS
  kpds(3) = 3       ! grid id
  kpds(4) = 128     ! GDS included, no BMS
  kpds(5) = 11      ! temperature
  kpds(6) = 105     ! height above ground
  kpds(7) = 2       ! 2 m
  kpds(8) = 24      ! year of century
  kpds(9) = 3       ! month
  kpds(10) = 15     ! day
  kpds(11) = 12     ! hour
  kpds(13) = 1      ! hours
  kpds(18) = 1      ! GRIB edition
  kpds(19) = 2      ! parameter table version
  kpds(21) = 21     ! century
  kpds(22) = 1      ! decimal scale factor

  kgds = 0
  kgds(1) = 0       ! lat/lon grid
  kgds(2) = nx
  kgds(3) = ny
  kgds(4) = 0
  kgds(5) = 0
  kgds(6) = 128
  kgds(7) = 1000
  kgds(8) = 2000
  kgds(9) = 1000
  kgds(10) = 1000
  kgds(11) = 64
  kgds(20) = 255

  lb = .true.
  f = [(270.0 + i, i = 1, nx*ny)]

  call baopenw(51, trim(fname), iret)
  if (iret /= 0) stop 1
  call putgb(51, nx*ny, kpds, kgds, lb, f, iret)
  if (iret /= 0) then
     print *, 'putgb failed, iret = ', iret
     stop 2
  end if
  call baclose(51, iret)
end program make_grib1
