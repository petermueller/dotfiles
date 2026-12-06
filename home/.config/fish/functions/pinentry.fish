function pinentry --description 'the pinentry program gpg-agent uses on this OS'
    if command -q pinentry-mac
        pinentry-mac $argv
    else
        command pinentry $argv
    end
end
