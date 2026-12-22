import platform
import argparse
import time
import os
import math
import subprocess
import sys
import shutil


WINDOWS = "Windows"
MAC = "Darwin"


def copy_large_file(src, dst):
    '''
    Copy a large file showing progress.
    '''
    print(f"copying {src} --> {dst}")
    if os.path.exists(src) is False:
        print(f"ERROR: file does not exist:{src}")
        sys.exit(1)

    # Start the timer and get the size.
    start = time.time()
    size = os.stat(src).st_size
    print('{} bytes'.format(size))

    # Adjust the chunk size to the input size.
    divisor = 1000  # 1%
    chunk_size = math.ceil(size / divisor)
    while chunk_size == 0 and divisor > 0:
        divisor /= 10
        chunk_size = size / divisor
    print('chunk size is {}'.format(chunk_size))

    # Copy.
    try:
        with open(src, 'rb') as ifp:
            with open(dst, 'wb') as ofp:
                copied = 0  # bytes
                chunk = ifp.read(chunk_size)
                print_count = 0
                while chunk:
                    # Write and calculate how much has been written so far.
                    ofp.write(chunk)
                    copied += len(chunk)
                    per = 100. * float(copied) / float(size)

                    # Calculate the estimated time remaining.
                    elapsed = time.time() - start  # elapsed so far
                    avg_time_per_byte = elapsed / float(copied)
                    remaining = size - copied
                    est = remaining * avg_time_per_byte
                    est1 = size * avg_time_per_byte
                    eststr = 'rem={:>.1f}s, tot={:>.1f}s'.format(est, est1)

                    # Write out the status.
                    if print_count%100 == 0:
                        print('{:>6.1f}%  {}  {} --> {} '.format(per, eststr, src, dst))
                    #sys.stdout.flush()
                    print_count += 1
                    # Read in the next chunk.
                    chunk = ifp.read(chunk_size)

    except IOError as obj:
        print('\nERROR: {}'.format(obj))
        sys.exit(1)

    elapsed = time.time() - start
    print('copied "{}" --> "{}" in {:>.1f}s"'.format(src, dst, elapsed))


def main():
    args = parser.parse_args()
    current_system = platform.system()
    print(current_system)
    
    if args.src_path and args.src_path != "None":
        src_path = args.src_path
    else:
        print("Src LPZ path is missing")

    if os.path.exists(src_path):
        print("Source File Found")
    else:
        print("Source file is missing")

    print(f"Source Path is ::=> {src_path}")

    if args.dest_file and args.dest_file != "None":
        dest_path = args.dest_file
    else:
        print("Destination path is missing")
    
    if os.path.exists(dest_path):
        print("Destiation path exist")
   
    else:
        print("Destination path doesn't exist.")

    print("Mounting the windows destination directory")
    dir_op= subprocess.Popen(["mkdir", "/Users/crestron/OmniMount"],stdout=subprocess.PIPE)

    test = subprocess.Popen(["ping","-W","2","-c", "1", "192.168.1.70"], stdout=subprocess.PIPE)
    output = test.communicate()[0]



    print(f"Destination File Path ::=> {dest_path}")

    copy_large_file(src_path, dest_path)

    

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='FW Image Arguments')
    parser.add_argument("--src_path", action="store", help="e.g. PATH=/Crestdata2/codestore/SWTools/.../RC ")
    parser.add_argument("--dest_file", action="store", help="e.g. Crestron Construct 1.0800.0060.exe or Crestron Construct 1.0800.0060.pkg ")
    main()


# /Users/crestron/Desktop/