class ComplexNumber {
	private double real;
	private double imaginary;

	ComplexNumber(double real, double imaginary) {
		this.real = real;
		this.imaginary = imaginary;
	}

	ComplexNumber add(ComplexNumber c2) {
		return new ComplexNumber(this.real + c2.real, this.imaginary + c2.imaginary);
	}

	ComplexNumber squared() {
		double newReal = this.real * this.real - this.imaginary * this.imaginary;
		double newImag = 2 * this.real * this.imaginary;
		return new ComplexNumber(newReal, newImag);
	}

	double abs() {
		return Math.sqrt(this.real * this.real + this.imaginary * this.imaginary);
	}
}
