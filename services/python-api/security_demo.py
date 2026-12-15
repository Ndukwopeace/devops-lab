# Deliberately insecure code for testing SAST
def insecure_function(user_input):
    return eval(user_input)
