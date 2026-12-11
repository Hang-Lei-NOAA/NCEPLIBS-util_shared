OBJS=   cwordsh.o

LIBS=   ${W3NCO_LIB4} ${BUFR_LIB4}

cwordsh:
	ifort -O3 -assume noold_ldout_format -Xlinker -s -o cwordsh cwordsh.f $(LIBS)
clean:
	-rm -f $(OBJS)


