import os

for root, dirs, files in os.walk("."):
    for file in files:
        path = os.path.join(root, file)

        if os.path.getsize(path) == 0:
            print(path)