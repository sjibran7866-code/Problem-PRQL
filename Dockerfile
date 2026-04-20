FROM public.ecr.aws/d3j8x8q7/olympus-base:latest

# Install Rust toolchain matching the repo's rust-toolchain.toml
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y \
    --default-toolchain 1.94.1
ENV PATH="/root/.cargo/bin:${PATH}"

# Install cargo2junit for JUnit XML output
RUN cargo install cargo2junit

# Clone repo at exact commit
WORKDIR /app
RUN git clone https://github.com/PRQL/prql.git prql
WORKDIR /app/prql
RUN git checkout d4269b1eaf8396ff5bfe5ad4b0b8eec945327944

# Reduce debug info to speed up build and shrink image
ENV RUSTFLAGS="-C debuginfo=0"

# Pre-build all dependencies and compile tests (no network needed at runtime)
RUN cargo build --package prqlc --tests 2>&1 | tail -5

# Copy test runner script
COPY test.sh /app/prql/test.sh
RUN chmod +x /app/prql/test.sh

ENTRYPOINT ["/bin/bash"]
