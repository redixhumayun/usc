class ComplexNumber {
  private double real;
  private double imaginary;

  ComplexNumber(double real, double imaginary) {
    this.real = real;
    this.imaginary = imaginary;
  }

  ComplexNumber add(ComplexNumber c2) {
    return ComplexNumber(this.real + c2.real, this.imaginary + c2.imaginary);
  }

  ComplexNumber squared() {
    double new_real = Math.pow(this.real, 2) - Math.pow(this.imaginary, 2);
    double new_imag = 2 * this.real * this.imaginary;
    return ComplexNumber(new_real, new_imag);
  }

  double abs() {
    return Math.sqrt(Math.pow(this.real, 2) + Math.pow(this.imaginary, 2));
  }
}


