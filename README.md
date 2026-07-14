# Makefile Project Template

This a low-level project template. Allows for quick creation of a new project with minimal setup. <br>
After importing the template you must rename one on the function from files in src to main and select platform in the Makefile (Uncomment needed).


### Settings

- Makefile support Linux, Windows and AVR. Either change the platform in the Makefile or when calling make add <code>PLATFORM=platform</code>
- Makefile support debug and release. Either change the mode in the Makefile or when calling make add <code>MODE=mode</code>
- To change the c/c++ version edit CVER/CPPVER the Makefile or add <code>CVER/CPPVER=version</code> when calling make.



### Development Platform: Linux

## Supported Platforms:
- Windows
- Linux
- AVR
- CH32


## Supported Programming Languages:
- NASM Assembly
- C
- C++

## Make Command
### Build
    make build
### Run
    make run
### Hot compilation
    make watch
### Profiling
    make profile

### Creating a graph in build/graph.png
    make graph
### Creating an html graph in build/graph.html
    make graph-html

### Cleaning
    make clean



### VS Code Support
If using VS Code you can press f5 for compilation and debugger. It only works for Linux platform.