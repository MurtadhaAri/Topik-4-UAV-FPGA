# System 4 -- Fixed-Point & Bit-Accurate C Model
CC      ?= gcc
CSTD    ?= -std=c99
WARN    := -Wall -Wextra -Wpedantic
OPT     ?= -O2
INC     := -Iinclude -Iinclude/core -Iinclude/model -Iinclude/analysis -Iinclude/team -Ithird_party/icd
CFLAGS  := $(CSTD) $(WARN) $(OPT) $(INC)
LDLIBS  := -lm
BUILD   := build
OBJ     := $(BUILD)/obj
BIN     := $(BUILD)/bin

SRC     := $(wildcard src/core/*.c) $(wildcard src/model/*.c) $(wildcard src/analysis/*.c) $(wildcard src/team/*.c)
LIB_OBJ := $(patsubst src/%.c,$(OBJ)/%.o,$(SRC))
HDRS    := $(wildcard include/*.h include/*/*.h)

UNIT    := test_fixed_math test_divider test_cordic test_adapter test_quant_stress test_models test_team_compat test_apfx

# Kode tim (third_party/team, lihat SOURCES.md). Role 3 memakai ekf_types_v2.h dan Role 1/2/5 memakai
# ekf_types.h ICD; keduanya memakai guard EKF_TYPES_H, jadi dikompilasi dengan include path terpisah.
TEAM_OBJ := $(OBJ)/team/s3/ekf_algebra_v2.o $(OBJ)/team/s3/ekf_algebra_v2_adapter.o \
            $(OBJ)/team/s5/ekf_predict.o $(OBJ)/team/s5/meas_update.o $(OBJ)/team/s5/ekf_algebra_bridge.o
TEAM_S5_INC := -Ithird_party/icd -Ithird_party/team/s5 -Iinclude/model
AUDIT   := $(BIN)/s4_team_audit
UNIT_BIN:= $(addprefix $(BIN)/,$(UNIT))
PROOF   := $(BIN)/system4_proof

.PHONY: all lib tests test proof analysis audit clean
all: lib tests $(PROOF) $(BIN)/run_analysis $(AUDIT) $(BIN)/test_s3emu

lib: $(LIB_OBJ)

$(OBJ)/%.o: src/%.c $(HDRS)
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c $< -o $@

$(BIN)/test_%: tests/unit/test_%.c $(LIB_OBJ) tests/unit/test_util.h
	@mkdir -p $(BIN)
	$(CC) $(CFLAGS) -Itests/unit $< $(LIB_OBJ) -o $@ $(LDLIBS)

$(PROOF): tests/proof/system4_proof.c $(LIB_OBJ) $(HDRS)
	@mkdir -p $(BIN)
	$(CC) $(CFLAGS) $< $(LIB_OBJ) -o $@ $(LDLIBS)

$(BIN)/run_analysis: tools/run_analysis.c $(LIB_OBJ) $(HDRS)
	@mkdir -p $(BIN)
	$(CC) $(CFLAGS) $< $(LIB_OBJ) -o $@ $(LDLIBS)

$(OBJ)/team/s3/%.o: third_party/team/s3/%.c third_party/team/s3/ekf_types_v2.h
	@mkdir -p $(dir $@)
	$(CC) $(CSTD) $(OPT) -Ithird_party/team/s3 -c $< -o $@

$(OBJ)/team/s5/%.o: third_party/team/s5/%.c $(wildcard third_party/team/s5/*.h)
	@mkdir -p $(dir $@)
	$(CC) $(CSTD) $(OPT) $(TEAM_S5_INC) -c $< -o $@

$(AUDIT): tools/s4_team_audit.c $(LIB_OBJ) $(TEAM_OBJ) $(HDRS)
	@mkdir -p $(BIN)
	$(CC) $(CFLAGS) -Ithird_party/team/s5 $< $(LIB_OBJ) $(TEAM_OBJ) -o $@ $(LDLIBS)

$(BIN)/test_s3emu: tests/unit/test_s3emu.c $(LIB_OBJ) $(TEAM_OBJ) tests/unit/test_util.h
	@mkdir -p $(BIN)
	$(CC) $(CFLAGS) -Itests/unit -Ithird_party/team/s5 $< $(LIB_OBJ) $(TEAM_OBJ) -o $@ $(LDLIBS)

tests: $(UNIT_BIN)

test: all
	./scripts/run_all_tests.sh

proof: $(PROOF)
	$(PROOF) results

audit: $(AUDIT)
	$(AUDIT) third_party/team/s5/flight_input.csv results/team_audit

analysis: $(BIN)/run_analysis
	$(BIN)/run_analysis results 60
	python3 scripts/plot_results.py results

clean:
	rm -rf $(BUILD)
