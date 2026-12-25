# Renders a song for the music Python package, which writes achant.abc and
# achant.conf into a directory beside this one (cache/) and runs make there.
ECANTORIX = ../ecantorix.pl
# Where espeak says its data is, rather than where one Linux layout puts it.
ESPEAK_DATA ?= $(shell espeak --version | sed -n 's/.*Data at: //p')
# Copied under its own name, since espeak looks for espeak-data and
# espeak-ng for espeak-ng-data.
DATA = $(or $(notdir $(ESPEAK_DATA)),espeak-data)
# The extra voices control files include by relative path.
EXTRAVOICES ?= ../examples/extravoices

ALL = \
      achant.wav \

all: $(ALL)
all: .FORCE

.FORCE:

extravoices:
	cp -R $(EXTRAVOICES) extravoices

$(DATA): extravoices
# With no directory to copy from, cp below would start at the root.
	@test -d "$(ESPEAK_DATA)" || { echo "espeak --version names no data" \
		"directory: give its path as ESPEAK_DATA" >&2; exit 1; }
	$(RM) -r $(DATA)
	mkdir $(DATA)
	cp -R $(ESPEAK_DATA)/* $(DATA)/
	cp -R ~/$(DATA)/* $(DATA)/ || true
	cp extravoices/* $(DATA)/voices/\!v

%.mid: %.abc
	abc2midi $< 0 -o $@

# Redirected rather than piped through tee: through a pipe, make saw tee's
# exit status and carried on when the script failed.
%.mmp %.ass: %.mid %.conf $(DATA)
	mkdir -p cache
	$(ECANTORIX) -C $*.conf -c cache -O mmp -o $*.mmp $< > $*.ass

%.wav %.ass: %.mid %.conf $(DATA)
	mkdir -p cache
	$(ECANTORIX) -C $*.conf -c cache -O wav -o $*.wav $< > $*.ass

%-xon.mid %.ass: %.mid %.conf $(DATA)
	mkdir -p cache
	$(ECANTORIX) -C $*.conf -c cache -O mid --output-mid-prefix=vocals: -o $*-xon.mid $< > $*.ass

clean:
	$(RM) -r $(DATA) extravoices cache
	$(RM) *.wav *.mid *.mmp *.ass
