## Java Overview

- **Java origin**: Created by James Gosling at Sun/Oracle; renamed from Oak; released 1995
- **Philosophy**: "Write once, run anywhere" (WORA) — portability from Day One
- **JVM**: Virtual processor abstraction; executes compiled **bytecode** (not native code); provides security, garbage collection, portability, threading
- **Compilation flow**: `.java` → `javac` → `.class` bytecode → JVM executes → OS → Hardware
- **Run**: `java ClassName` or `java -jar App.jar`; never run `.class` directly
- **JAR files**: Compressed packages of `.class` files; require manifest specifying main class
- **Apps vs Applets**: Apps run locally on JVM; Applets run in browser (deprecated — use JavaScript instead)
- **Type sizes**: IDENTICAL across all processors (key portability benefit)
- **Entry point**: `public static void main(String[] args)` — every program starts here
- **Rule**: ALL code must be inside a class; no global variables or free-standing functions

## Primitive Data Types

- **8 primitives**: `byte` (8b), `short` (16b), `int` (32b), `long` (64b), `float` (32b), `double` (64b), `char` (16b Unicode), `boolean`
- **int range**: -2,147,483,648 to 2,147,483,647
- **double**: more precision than float; default `0.0`
- **char**: 16-bit Unicode, range 0–65535
- **Wrapper classes**: `Integer`, `Double`, etc. — used for type parameterization (`ArrayList<Integer>`) and static methods (`Integer.rotateLeft(x, 2)`); not used in normal code directly

## Arrays

- **1D**: `int[] arr = new int[5];` — indices `[0]`..`[4]`; uninitialized = `0`; out of bounds = error
- **2D one-step**: `int[][] board = new int[8][8];`
- **2D jagged**: declare rows array, then loop to allocate each row separately
- **Object arrays**: initially `null`; must populate with constructors
- **Enumerated for loop**: `for (int item : numbers) { }` — iterates over array/collection

## Flow Control

- **Loops**: `while`, `do-while` (runs at least once), `for(init; condition; step)`
- **break**: exits loop early; **continue**: skips rest of current iteration
- **switch**: multi-way branch
- **instanceof**: `c instanceof C` — checks actual (subclass) type of object at runtime

## Static Functions

- Attached to **class**, not objects; callable without instantiation
- Call from same class: `squared()` or `ClassName.squared()`; from other class: `ClassName.squared()`
- Inside static functions: can create objects, call constructors, return objects
- All `Math.*` calls (`Math.pow`, `Math.sin`) are static

## Classes & Objects

- **Class syntax**: `class A { }` — contains related data (members) and methods
- **Instantiation**: `A obj = new A();` — `new` allocates memory; constructor initializes
- **hashCode()**: every Java object has a unique internal ID assigned by JVM
- **Constructor**: same name as class; **no return type** (not even `void`); no `return` statement
- **toString()**: implement `public String toString()` to customize `System.out.println(obj)` output — called automatically
- **Multiple classes**: compiled separately; linked at runtime via CLASSPATH

## Access Modifiers

- **public**: accessible everywhere
- **private**: accessible only within the class
- **protected**: accessible within the class AND all derived/subclasses; not to the outside world ("inheritance-friendly private")
- Every function in a class (including static) has access to ALL class variables/methods

## Static + Private Access

- Static methods belong to class, not instances — need an object reference to access instance variables
- Example: `Main n = new Main(); double y = n.x;` — static `main` accessing private `x` via object

## Inheritance

- **Syntax** (Java): `class FilledCircle extends Circle`
- **Syntax** (C++): `class Rectangle: public shape2D`
- Derived class inherits all **public** and **protected** members/methods; NOT private
- Derived class can: add new members/methods, override base methods
- **Constructor order**: **parent constructor called first**, then child
- **C++ parent constructor call**: colon notation — `Square(int side) : Rectangle(side, side) { }`
- Java uses `super()` to call parent constructor
- Multi-level: `Square → Rectangle → shape2D`; must chain constructors, cannot skip levels
- Base class pointer can point to derived class object: `shape2D *sh = new Square(4);`

## Abstract Classes & Interfaces

- **Abstract class**: mix of concrete + abstract methods; cannot be instantiated directly; subclasses MUST implement all abstract methods
- **Abstract syntax**: `abstract class Paintable { abstract void paint(Graphics g); }`
- **Interface**: pure contract — only method signatures, no bodies; all methods must be implemented
- **Interface syntax**: `class X implements A, B`
- Java has **no multiple inheritance** (`extends` one class only) but supports **multiple interfaces**
- Interfaces are the workaround for multiple inheritance limitation
- **Separation**: interface = "what"; implementation = "how"

## Virtual Functions (C++)

- **Not virtual**: base class method always called (static binding) — `sh->prtShape()` calls `shape2D::prtShape()`
- **virtual**: runtime/dynamic binding — derived version called if it exists; base version otherwise
- **Pure virtual**: `virtual void prtShape() = 0;` — derived version ALWAYS called; derived class REQUIRED to implement it
- Class with pure virtual function = **abstract class** — cannot instantiate directly
- Enables **plugin architecture**: main program calls virtual method; plugin provides derived implementation written later

## final Keyword

- **final variable**: immutable after initialization; compile-time error if reassigned
- **final method**: cannot be overridden in subclasses
- **final class**: cannot be subclassed ("dynasty ends")

## Inner Classes

- Class defined INSIDE another class
- Has FULL access to outer class's data (even private) — unlike subclasses
- Keep inner classes `private` for encapsulation

## File I/O

- **Text output**: `File` + `FileOutputStream` + `PrintStream` — use `out.println(...)`
- **Binary output**: `File` + `FileOutputStream` only (no `PrintStream`)
- **Text input**: `FileReader` + `BufferedReader`; read line-by-line with `br.readLine()`
- **Image output**: `.ppm` (color RGB), `.pgm` (grayscale)
- **CSV export**: write comma-separated values to shuttle data to spreadsheets/databases

## Tokenizing

- **Goal**: split strings into tokens (words/numbers)
- **String.split()**: `String[] toks = s.split(" ");` — splits by delimiter into array
- **StringTokenizer**: dedicated class for tokenizing
- **File reading + tokenizing**: `FileReader` + `BufferedReader` → read lines → `split()` each line

## URL Fetching

- `URL myURL = new URL("http://...");`
- `BufferedReader in = new BufferedReader(new InputStreamReader(myURL.openStream()));`
- Read lines with `in.readLine()` — basis for browsers, web crawlers

## Equality: == vs .equals()

- **`==`**: checks **reference equality** — are both variables pointing to the same object in memory?
- **`.equals()`**: checks **value equality** — do both objects have the same content?
- `new String("hello") == new String("hello")` → `false` (different objects)
- `new String("hello").equals(new String("hello"))` → `true` (same content)
- Rule: always use `.equals()` to compare object values; `==` only for primitives or checking same reference

## Object Creation Methods

- **`new` operator**: `A a = new A();` — standard
- **`Class.forName()`**: `Object ob = Class.forName("A").newInstance();` — dynamic class loading by name
- **`.clone()`**: copies existing objects; must implement `Cloneable`; simple assignment (`b = a`) creates reference, NOT a copy

## Reflection API

- **Purpose**: invoke classes and methods specified at runtime as strings (not known at compile time)
- `Class.forName(className)` → get class; `.newInstance()` → create object
- `obj.getClass().getMethod("meth")` → get Method object; `method.invoke(obj)` → call it
- Useful for plugin systems, dynamic dispatch; handles multiple exception types

## Threads

- Independent execution units within a program
- **Method 1 — extend Thread**: `class MyThread extends Thread { public void run() { } }` → `new MyThread().start()`
- **Method 2 — implement Runnable**: `class MyRunnable implements Runnable { public void run() { } }` → `new Thread(new MyRunnable()).start()`
- Use `Runnable` if you need to extend another class later
- `Thread.currentThread()` — reference to currently running thread

## Argument Parsing

- `String[] args` in `main` receives command-line arguments
- Space-separated; access as `args[0]`, `args[1]`; check `args.length`
- Run with: `java ClassName arg1 arg2`

## Exception Handling

- `main() throws IOException` — throws up to caller
- `try { } catch (Exception e) { }` — handle locally
- General rule: catch locally OR declare `throws` in method signature

## 3D Printing / VRML

- **STL format**: text-based; each `facet` has a `normal` and `outer loop` with 3 `vertex` entries
- **VRML 2.0**: text-based 3D scene files (`.wrl`); required header `#VRML V2.0 utf8`; Shape node with appearance + geometry (Sphere, Box, Cylinder)
- **X3D**: more complex 3D format alternative to STL

## Black-Scholes Model

- Pricing model for **call** (right to buy) and **put** (right to sell) options
- **Strike price**: price at which option can be exercised
- **In the money**: market price favorable vs strike price
- **6 variables**: volatility, option type, stock price, time, strike price, risk-free rate
- **European call option**: can only be exercised on expiration date
- Eliminates arbitrage opportunities

## Other Languages

- **Philosophy**: different languages for different domains — use the right tool ("Swiss Army knife")
- **R**: statistical analysis; **Julia**: numerical computing; **Python**: data science/general
- **Swift**: iOS/Apple; **Dart**: mobile/web (Flutter); **Rust**: systems programming, memory safety
- **SQL**: database queries; **JavaScript**: interactive web; **C#**: enterprise/graphics
- **WASM**: browser bytecode; **FORTH**: stack-based; **PostScript**: document description
- **Music**: CSound, SuperCollider, Pd; **3D/Art**: OpenSCAD, VRML, DBN
- **Node-RED**: particularly useful tool for microcontroller/IoT projects
