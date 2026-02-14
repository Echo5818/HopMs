#!/bin/bash

# Fix the password error message by removing accents
# This script properly escapes the sed replacement

cd /var/www/hopms5/backend

# Use a different delimiter (|) instead of / to avoid issues with quotes
# Also properly escape single quotes in the replacement string
sed -i '285s|.*|            raise serializers.ValidationError("Mot de passe incorrect. Si vous l'\''avez oublie, utilisez '\''Mot de passe oublie'\''.")|' users/serializers.py

# Verify the change
echo "Verification of line 285:"
sed -n '285p' users/serializers.py

# Show context (lines 284-288)
echo -e "\nContext (lines 284-288):"
sed -n '284,288p' users/serializers.py
