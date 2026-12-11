#!/bin/bash
# Run every MNIST test input in inputs/mnist through the pretrained network
# and compare the printed digit against the plaintext label.
#
#   bash tools/test_mnist.sh          # all nine inputs
#   bash tools/test_mnist.sh 2 7      # only the numbered inputs
#
# Note: the course says mnist_input2 and mnist_input7 are expected to be
# misclassified, so a full house is not the goal here.

set -u
cd "$(dirname "$0")/.." || exit 1

outdir=outputs/test_mnist_main
mkdir -p "$outdir"

if [ "$#" -gt 0 ]; then
    inputs=()
    for n in "$@"; do
        inputs+=("inputs/mnist/bin/inputs/mnist_input$n.bin")
    done
else
    inputs=(inputs/mnist/bin/inputs/mnist_input*.bin)
fi

pass=0
total=0
for input in "${inputs[@]}"; do
    total=$((total + 1))
    name=${input##*/}
    n=${name#mnist_input}
    n=${n%.bin}
    label=$(tr -d '[:space:]' < "inputs/mnist/txt/labels/label$n.txt")
    out="$outdir/student_mnist_outputs_$n.bin"

    printed=$(java -jar tools/venus.jar src/main.s -ms -1 \
        inputs/mnist/bin/m0.bin inputs/mnist/bin/m1.bin \
        "$input" "$out" 2>/dev/null | tr -d '[:space:]')

    if [ "$printed" = "$label" ]; then
        result=ok
        pass=$((pass + 1))
    else
        result=wrong
        case "$n" in
            2|7) result="$result (known misclassification)" ;;
        esac
    fi
    printf '%-24s expected %s  predicted %-3s %s\n' "$name" "$label" "${printed:-?}" "$result"
done

printf '\n%d/%d correct\n' "$pass" "$total"
