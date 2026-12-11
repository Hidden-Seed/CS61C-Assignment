import os
import struct

from unittest import TestCase
from framework import AssemblyTest, print_coverage


class TestAbs(TestCase):
    def test_zero(self):
        t = AssemblyTest(self, "abs.s")
        # load 0 into register a0
        t.input_scalar("a0", 0)
        # call the abs function
        t.call("abs")
        # check that after calling abs, a0 is equal to 0 (abs(0) = 0)
        t.check_scalar("a0", 0)
        # generate the `assembly/TestAbs_test_zero.s` file and run it through venus
        t.execute()

    def test_one(self):
        # same as test_zero, but with input 1
        t = AssemblyTest(self, "abs.s")
        t.input_scalar("a0", 1)
        t.call("abs")
        t.check_scalar("a0", 1)
        t.execute()

    def test_minus_one(self):
        t = AssemblyTest(self, "abs.s")
        t.input_scalar("a0", -1)
        t.call("abs")
        t.check_scalar("a0", 1)
        t.execute()

    @classmethod
    def tearDownClass(cls):
        print_coverage("abs.s", verbose=False)


class TestRelu(TestCase):
    def test_simple(self):
        t = AssemblyTest(self, "relu.s")
        # create an array in the data section
        array0 = t.array([1, -2, 3, -4, 5, -6, 7, -8, 9])
        # load address of `array0` into register a0
        t.input_array("a0", array0)
        # set a1 to the length of our array
        t.input_scalar("a1", len(array0))
        # call the relu function
        t.call("relu")
        # check that the array0 was changed appropriately
        t.check_array(array0, [1, 0, 3, 0, 5, 0, 7, 0, 9])
        # generate the `assembly/TestRelu_test_simple.s` file and run it through venus
        t.execute()
    
    def test_error(self):
        t = AssemblyTest(self, "relu.s")
        array0 = t.array([])
        t.input_array("a0", array0)
        t.input_scalar("a1", len(array0))
        t.call("relu")
        t.execute(code=78)

    @classmethod
    def tearDownClass(cls):
        print_coverage("relu.s", verbose=False)


class TestArgmax(TestCase):
    def test_simple(self):
        t = AssemblyTest(self, "argmax.s")
        # create an array in the data section
        array0 = t.array([1, 5, 3, -2, 7, -8, 4])
        # load address of the array into register a0
        t.input_array("a0", array0)
        # set a1 to the length of the array
        t.input_scalar("a1", len(array0))
        # call the `argmax` function
        t.call("argmax")
        # check that the register a0 contains the correct output
        t.check_scalar("a0", 4)
        # generate the `assembly/TestArgmax_test_simple.s` file and run it through venus
        t.execute()

    def test_multiple(self):
        t = AssemblyTest(self, "argmax.s")
        array0 = t.array([1, 5, 3, -2, 7, -8, 7])
        t.input_array("a0", array0)
        t.input_scalar("a1", len(array0))
        t.call("argmax")
        t.check_scalar("a0", 4)
        t.execute()

    def test_all_negative(self):
        t = AssemblyTest(self, "argmax.s")
        array0 = t.array([-5, -2, -9])
        t.input_array("a0", array0)
        t.input_scalar("a1", len(array0))
        t.call("argmax")
        t.check_scalar("a0", 1)
        t.execute()

    def test_max_at_start(self):
        t = AssemblyTest(self, "argmax.s")
        array0 = t.array([7, 1, 2])
        t.input_array("a0", array0)
        t.input_scalar("a1", len(array0))
        t.call("argmax")
        t.check_scalar("a0", 0)
        t.execute()

    def test_single_element(self):
        t = AssemblyTest(self, "argmax.s")
        array0 = t.array([3])
        t.input_array("a0", array0)
        t.input_scalar("a1", 1)
        t.call("argmax")
        t.check_scalar("a0", 0)
        t.execute()

    def test_tie_at_start(self):
        t = AssemblyTest(self, "argmax.s")
        array0 = t.array([7, 7, 1])
        t.input_array("a0", array0)
        t.input_scalar("a1", len(array0))
        t.call("argmax")
        t.check_scalar("a0", 0)
        t.execute()

    def test_error(self):
        t = AssemblyTest(self, "argmax.s")
        array0 = t.array([])
        t.input_array("a0", array0)
        t.input_scalar("a1", len(array0))
        t.call("argmax")
        t.execute(code=77)

    @classmethod
    def tearDownClass(cls):
        print_coverage("argmax.s", verbose=False)


class TestDot(TestCase):
    def test_simple(self):
        t = AssemblyTest(self, "dot.s")
        # create arrays in the data section
        array0 = t.array([i for i in range(1, 10)])
        array1 = t.array([i for i in range(1, 10)])
        # load array addresses into argument registers
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        # load array attributes into argument registers
        t.input_scalar("a2", len(array0))
        t.input_scalar("a3", 1)
        t.input_scalar("a4", 1)
        # call the `dot` function
        t.call("dot")
        # check the return value
        t.check_scalar("a0", 285)
        t.execute()

    def test_stride(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([i for i in range(1, 10)])
        array1 = t.array([i for i in range(1, 10)])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        # v0 = [1, 2, 3], v1 = [1, 3, 5]
        t.input_scalar("a2", 3)
        t.input_scalar("a3", 1)
        t.input_scalar("a4", 2)
        t.call("dot")
        t.check_scalar("a0", 22)
        t.execute()

    def test_error1(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([i for i in range(1, 10)])
        array1 = t.array([i for i in range(1, 10)])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        # v0 = [1, 2, 3], v1 = [1, 3, 5]
        t.input_scalar("a2", 0)
        t.input_scalar("a3", 1)
        t.input_scalar("a4", 2)
        t.call("dot")
        t.execute(code=75)

    def test_error2(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([i for i in range(1, 10)])
        array1 = t.array([i for i in range(1, 10)])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        t.input_scalar("a2", 3)
        t.input_scalar("a3", 1)
        t.input_scalar("a4", 0)
        t.call("dot")
        t.execute(code=76) 

    def test_stride_v0(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([1, 2, 3, 4, 5, 6])
        array1 = t.array([1, 2, 3])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        # v0 = [1, 3, 5] with stride 2, v1 = [1, 2, 3] with unit stride
        t.input_scalar("a2", 3)
        t.input_scalar("a3", 2)
        t.input_scalar("a4", 1)
        t.call("dot")
        t.check_scalar("a0", 22)
        t.execute()

    def test_stride_both(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([1, 2, 3, 4, 5, 6])
        array1 = t.array([7, 8, 9, 10, 11, 12])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        # v0 = [1, 3, 5], v1 = [7, 9, 11]
        t.input_scalar("a2", 3)
        t.input_scalar("a3", 2)
        t.input_scalar("a4", 2)
        t.call("dot")
        t.check_scalar("a0", 89)
        t.execute()

    def test_different_arrays(self):
        # different values keep a mixed-up pointer from going unnoticed
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([1, 2, 3])
        array1 = t.array([4, 5, 6])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        t.input_scalar("a2", 3)
        t.input_scalar("a3", 1)
        t.input_scalar("a4", 1)
        t.call("dot")
        t.check_scalar("a0", 32)
        t.execute()

    def test_error_length_negative(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([1, 2, 3])
        array1 = t.array([4, 5, 6])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        t.input_scalar("a2", -1)
        t.input_scalar("a3", 1)
        t.input_scalar("a4", 1)
        t.call("dot")
        t.execute(code=75)

    def test_error_stride_v0(self):
        t = AssemblyTest(self, "dot.s")
        array0 = t.array([1, 2, 3])
        array1 = t.array([4, 5, 6])
        t.input_array("a0", array0)
        t.input_array("a1", array1)
        t.input_scalar("a2", 3)
        t.input_scalar("a3", 0)
        t.input_scalar("a4", 1)
        t.call("dot")
        t.execute(code=76)

    @classmethod
    def tearDownClass(cls):
        print_coverage("dot.s", verbose=False)


class TestMatmul(TestCase):

    def do_matmul(self, m0, m0_rows, m0_cols, m1, m1_rows, m1_cols, result=None, code=0):
        t = AssemblyTest(self, "matmul.s")
        # we need to include (aka import) the dot.s file since it is used by matmul.s
        t.include("dot.s")

        # create arrays for the arguments and to store the result
        array0 = t.array(m0)
        array1 = t.array(m1)
        array_out = t.array([0] * (len(result) if result is not None else 4))

        # load address of input matrices and set their dimensions
        t.input_array("a0", array0)
        t.input_scalar("a1", m0_rows)
        t.input_scalar("a2", m0_cols)
        t.input_array("a3", array1)
        t.input_scalar("a4", m1_rows)
        t.input_scalar("a5", m1_cols)
        # load address of output array
        t.input_array("a6", array_out)

        # call the matmul function
        t.call("matmul")

        # check the content of the output array when a result is expected
        if result is not None:
            t.check_array(array_out, result)

        # generate the assembly file and run it through venus, we expect the simulation to exit with code `code`
        t.execute(code=code)

    def test_simple(self):
        self.do_matmul(
            [1, 2, 3, 4, 5, 6, 7, 8, 9], 3, 3,
            [1, 2, 3, 4, 5, 6, 7, 8, 9], 3, 3,
            [30, 36, 42, 66, 81, 96, 102, 126, 150]
        )

    def test_1x1(self):
        self.do_matmul([2], 1, 1, [3], 1, 1, [6])

    def test_non_square(self):
        self.do_matmul(
            [1, 2, 3, 4, 5, 6], 2, 3,
            [7, 8, 9, 10, 11, 12], 3, 2,
            [58, 64, 139, 154]
        )

    def test_row_vector_times_column(self):
        self.do_matmul(
            [1, 2, 3], 1, 3,
            [4, 5, 6], 3, 1,
            [32]
        )

    def test_wide_output(self):
        # m = 2, k = 4: the output has more columns than rows
        self.do_matmul(
            [1, 2, 3, 4], 2, 2,
            [1, 2, 3, 4, 5, 6, 7, 8], 2, 4,
            [11, 14, 17, 20, 23, 30, 37, 44]
        )

    def test_tall_output(self):
        # m = 4, k = 2: the output has more rows than columns
        self.do_matmul(
            [3, 1, 4, 1], 4, 1,
            [2, 5], 1, 2,
            [6, 15, 2, 5, 8, 20, 2, 5]
        )

    def test_single_column_output(self):
        # m = 3, k = 1: the output is a column vector
        self.do_matmul(
            [1, 2, 3, 4, 5, 6, 7, 8, 9], 3, 3,
            [1, 2, 3], 3, 1,
            [14, 32, 50]
        )

    def test_single_row_output(self):
        # m = 1, k = 3
        self.do_matmul(
            [1, 2, 3, 4, 5, 6], 1, 6,
            [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18], 6, 3,
            [231, 252, 273]
        )

    def test_non_square_inner_dim(self):
        # n = 2, m = k = 3
        self.do_matmul(
            [1, 2, 3, 4, 5, 6], 3, 2,
            [7, 8, 9, 10, 11, 12], 2, 3,
            [27, 30, 33, 61, 68, 75, 95, 106, 117]
        )

    def test_error_m0_rows(self):
        self.do_matmul([1, 2, 3, 4], 0, 2, [1, 2, 3, 4], 2, 2, code=72)

    def test_error_m0_cols(self):
        self.do_matmul([1, 2, 3, 4], 2, 0, [1, 2, 3, 4], 2, 2, code=72)

    def test_error_m1_rows(self):
        self.do_matmul([1, 2, 3, 4], 2, 2, [1, 2, 3, 4], 0, 2, code=73)

    def test_error_m1_cols(self):
        self.do_matmul([1, 2, 3, 4], 2, 2, [1, 2, 3, 4], 2, 0, code=73)

    def test_error_mismatch(self):
        self.do_matmul([1, 2, 3, 4, 5, 6], 2, 3, [1, 2, 3, 4], 2, 2, code=74)

    def test_error_order(self):
        # m0 is checked before m1, so a bad m0 wins even when both are bad
        self.do_matmul([1, 2, 3, 4], 0, 0, [1, 2, 3, 4], 0, 0, code=72)

    @classmethod
    def tearDownClass(cls):
        print_coverage("matmul.s", verbose=False)


class TestReadMatrix(TestCase):

    def do_read_matrix(self, filename="inputs/test_read_matrix/test_input.bin", fail='', code=0):
        t = AssemblyTest(self, "read_matrix.s")
        # load address to the name of the input file into register a0
        t.input_read_filename("a0", filename)

        # allocate space to hold the rows and cols output parameters
        rows = t.array([-1])
        cols = t.array([-1])

        # load the addresses to the output parameters into the argument registers
        t.input_array("a1", rows)
        t.input_array("a2", cols)

        # call the read_matrix function
        t.call("read_matrix")

        # check the output from the function when it is expected to succeed
        if code == 0:
            t.check_array(rows, [3])
            t.check_array(cols, [3])
            t.check_array_pointer("a0", [1, 2, 3, 4, 5, 6, 7, 8, 9])

        # generate assembly and run it through venus
        t.execute(fail=fail, code=code)

    def test_simple(self):
        self.do_read_matrix()

    def test_fopen_error(self):
        self.do_read_matrix(fail='fopen', code=90)

    def test_malloc_error(self):
        self.do_read_matrix(fail='malloc', code=88)

    def test_fread_rows_error(self):
        self.do_read_matrix(fail='fread', code=91)

    def test_fread_cols_error(self):
        # only 4 bytes: the rows fread succeeds, the cols fread hits EOF
        self.do_read_matrix(filename="inputs/test_read_matrix/truncated_rows.bin", code=91)

    def test_fread_data_error(self):
        # header is complete but the body is shorter than rows * cols * 4 bytes
        self.do_read_matrix(filename="inputs/test_read_matrix/truncated_data.bin", code=91)

    def test_fclose_error(self):
        self.do_read_matrix(fail='fclose', code=92)

    @classmethod
    def tearDownClass(cls):
        print_coverage("read_matrix.s", verbose=False)


class TestWriteMatrix(TestCase):

    def do_write_matrix(self, fail='', code=0, rows=3, cols=3):
        t = AssemblyTest(self, "write_matrix.s")
        outfile = "outputs/test_write_matrix/student.bin"
        # load output file name into a0 register
        t.input_write_filename("a0", outfile)
        # load input array and other arguments
        array0 = t.array([1, 2, 3, 4, 5, 6, 7, 8, 9])
        t.input_array("a1", array0)
        t.input_scalar("a2", rows)
        t.input_scalar("a3", cols)
        # call `write_matrix` function
        t.call("write_matrix")
        # generate assembly and run it through venus
        t.execute(fail=fail, code=code)
        # compare the output file against the reference when the call succeeds
        if code == 0:
            t.check_file_output(outfile, "outputs/test_write_matrix/reference.bin")

    def test_simple(self):
        self.do_write_matrix()

    def test_fopen_error(self):
        self.do_write_matrix(fail='fopen', code=93)

    def test_fwrite_header_error(self):
        self.do_write_matrix(fail='fwrite', code=94)

    def test_fwrite_matrix_error(self):
        # a negative element count makes only the second fwrite fail
        self.do_write_matrix(rows=-1, cols=3, code=94)

    def test_fclose_error(self):
        self.do_write_matrix(fail='fclose', code=95)

    @classmethod
    def tearDownClass(cls):
        print_coverage("write_matrix.s", verbose=False)


class TestClassify(TestCase):

    def make_test(self):
        t = AssemblyTest(self, "classify.s")
        t.include("argmax.s")
        t.include("dot.s")
        t.include("matmul.s")
        t.include("read_matrix.s")
        t.include("relu.s")
        t.include("write_matrix.s")
        return t

    def test_simple0_input0(self):
        t = self.make_test()
        out_file = "outputs/test_basic_main/student0.bin"
        ref_file = "outputs/test_basic_main/reference0.bin"
        args = ["inputs/simple0/bin/m0.bin", "inputs/simple0/bin/m1.bin",
                "inputs/simple0/bin/inputs/input0.bin", out_file]
        # call classify function
        t.input_scalar("a2", 0)
        t.call("classify")
        # generate assembly and pass program arguments directly to venus
        t.execute(args=args)

        # compare the output file and
        t.check_file_output(out_file, ref_file)
        # compare the classification output with `check_stdout`

    @staticmethod
    def _path(relative):
        # the tests run from unittests/, venus runs from the project root
        return os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), relative)

    def _write_matrix(self, path, rows, cols):
        with open(self._path(path), "wb") as f:
            f.write(struct.pack("<ii", rows, cols))
            f.write(struct.pack("<%di" % (rows * cols), *([1] * (rows * cols))))

    def test_malloc_hidden_error(self):
        # 32768 x 1 times 1 x 16384 asks for 32768 * 16384 * 4 bytes of hidden
        # layer, which wraps to 2^31 and makes malloc fail
        d = "outputs/test_classify"
        m0 = f"{d}/m0_big.bin"
        m1 = f"{d}/m1_one.bin"
        inp = f"{d}/input_wide.bin"
        out = f"{d}/out.bin"
        os.makedirs(self._path(d), exist_ok=True)
        try:
            self._write_matrix(m0, 32768, 1)
            self._write_matrix(m1, 1, 1)
            self._write_matrix(inp, 1, 16384)
            t = self.make_test()
            t.input_scalar("a2", 0)
            t.call("classify")
            t.execute(args=[m0, m1, inp, out], code=88)
        finally:
            for p in (m0, m1, inp, out):
                if os.path.exists(self._path(p)):
                    os.remove(self._path(p))
            if os.path.isdir(self._path(d)) and not os.listdir(self._path(d)):
                os.rmdir(self._path(d))

    def test_malloc_output_error(self):
        # 1 x 1 times 1 x 16384 fits, but the 32768 x 1 m1 makes the output
        # allocation 32768 * 16384 * 4 bytes, which wraps to 2^31
        d = "outputs/test_classify"
        m0 = f"{d}/m0_one.bin"
        m1 = f"{d}/m1_tall.bin"
        inp = f"{d}/input_wide.bin"
        out = f"{d}/out.bin"
        os.makedirs(self._path(d), exist_ok=True)
        try:
            self._write_matrix(m0, 1, 1)
            self._write_matrix(m1, 32768, 1)
            self._write_matrix(inp, 1, 16384)
            t = self.make_test()
            t.input_scalar("a2", 0)
            t.call("classify")
            t.execute(args=[m0, m1, inp, out], code=88)
        finally:
            for p in (m0, m1, inp, out):
                if os.path.exists(self._path(p)):
                    os.remove(self._path(p))
            if os.path.isdir(self._path(d)) and not os.listdir(self._path(d)):
                os.rmdir(self._path(d))

    def test_wrong_argc(self):
        # classify must exit 89 when argc is not 5
        t = self.make_test()
        t.input_scalar("a2", 0)
        t.call("classify")
        t.execute(args=["inputs/simple0/bin/m0.bin"], code=89)

    @classmethod
    def tearDownClass(cls):
        print_coverage("classify.s", verbose=False)


class TestMain(TestCase):

    def run_main(self, inputs, output_id, label):
        args = [f"{inputs}/m0.bin", f"{inputs}/m1.bin", f"{inputs}/inputs/input0.bin",
                f"outputs/test_basic_main/student{output_id}.bin"]
        reference = f"outputs/test_basic_main/reference{output_id}.bin"
        t = AssemblyTest(self, "main.s", no_utils=True)
        t.call("main")
        t.execute(args=args, verbose=False)
        t.check_stdout(label)
        t.check_file_output(args[-1], reference)

    def test0(self):
        self.run_main("inputs/simple0/bin", "0", "2")

    def test1(self):
        self.run_main("inputs/simple1/bin", "1", "1")

