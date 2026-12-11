SHELL=          /bin/sh

LIBS=   ${W3EMC_LIBd} ${W3NCO_LIBd}

FC=             ifort
FFLAGS=        -i4 -r8 
LDFLAGS=       -g -O 

SRCS=    supvit_modules.f supvit_main.f
OBJS=    supvit_modules.o supvit_main.o

CMD       = supvit

all:	$(CMD)

$(CMD):	$(OBJS)
	$(FC) $(FFLAGS) $(LDFLAGS) -o $(@) $(OBJS) $(LIBS)
clean:
	-rm -rf *.o *.lst
