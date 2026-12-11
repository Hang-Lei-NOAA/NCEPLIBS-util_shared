SHELL=/bin/sh
#
# This makefile was produced by /usr/bin/fmgen at 02:16:54 PM on 01/24/97
# If it is invoked by the command line
#	make -f makefile
# it will compile the fortran modules indicated by SRCS into the object
# modules indicated by OBJS and produce an executable named a.out.
#
# If it is invoked by the command line
#	make -f makefile a.out.prof
# it will compile the fortran modules indicated by SRCS into the object
# modules indicated by OBJS and produce an executable which profiles
# named a.out.prof.
#
# To remove all the objects but leave the executables use the command line
#	make -f makefile clean
#
# To remove everything but the source files use the command line
#	make -f makefile clobber
#
# To remove the source files created by /usr/bin/fmgen and this makefile
# use the command line
#	make -f makefile void
#
# The parameters SRCS and OBJS should not need to be changed.  If, however,
# you need to add a new module add the name of the source module to the
# SRCS parameter and add the name of the resulting object file to the OBJS
# parameter.  The new modules are not limited to fortran, but may be C, YACC,
# LEX, or CAL.  An explicit rule will need to be added for PASCAL modules.
#
SRCS=   ED0TO1.f FORMGLBE.f MKGRB25.f SAVBUL.f \
        F25X25.f FORMGLBU.f PRTSUM.f SETUP.f \
        F5TO25.f GETBUL.f REGRIB2.f UVPOLE.f

OBJS=   ED0TO1.o FORMGLBE.o MKGRB25.o SAVBUL.o \
        F25X25.o FORMGLBU.o PRTSUM.o SETUP.o \
        F5TO25.o GETBUL.o REGRIB2.o UVPOLE.o

# Tunable parameters
#
# FC		Name of the fortran compiling system to use
# LDFLAGS	Flags to the loader
# LIBS		List of libraries
# CMD		Name of the executable
# PROFLIB	Library needed for profiling
#
FC =		ifort
LDFLAGS =	
LIBS=   ${W3NCO_LIB8} ${W3EMC_LIB8}

CMD =		mkgrb25
PROFLIB =	-lprof

# To perform the default compilation, use the first line
# To compile with flowtracing turned on, use the second line
# To compile giving profile additonal information, use the third line
# WARNING:  SIMULTANEOUSLY PROFILING AND FLOWTRACING IS NOT RECOMMENDED 
#FFLAGS =	
FFLAGS =      -O3 -g -convert big_endian -assume byterecl -assume noold_ldout_format -i8 -r8
#FFLAGS =	 -F
#FFLAGS =	 -Wf"-astatic"

# Lines from here on down should not need to be changed.  They are the
# actual rules which make uses to build a.out.
#
all:		$(CMD)
$(CMD):		$(OBJS)
	$(FC) $(LDFLAGS) -o $(@) $(OBJS) $(LIBS)

# Make the profiled version of the command and call it a.out.prof
#
$(CMD).prof:	$(OBJS)
	$(FC) $(LDFLAGS) -o $(@) $(OBJS) $(PROFLIB) $(LIBS)

clean:
	-rm -f $(OBJS)

clobber:	clean
	-rm -f $(CMD) $(CMD).prof

void:	clobber
	-rm -f $(SRCS) makefile
