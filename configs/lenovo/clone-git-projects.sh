# Each entry is DIRECTORY=REPOSITORY, with DIRECTORY relative to ~/Projects.
for project in \
  poll/poll-app=git@github.com:pomartel/poll-app.git \
  poll/poll-app.com=git@github.com:pomartel/fbpoll.co.git \
  poll/coderubik.com=git@github.com:pomartel/coderubik.com.git \
  poll/url-to-pdf-api=https://github.com/pomartel/url-to-pdf-api.git \
  sudomarchy=git@github.com:pomartel/sudomarchy.git \
  alexa-anylist-sync=git@github.com:pomartel/alexa-anylist-sync.git \
  OmaMarp=git@github.com:pomartel/OmaMarp.git \
  markdown-to-html=git@git.dti.crosemont.quebec:pmartel/markdown-to-html.git; do
  install_clone "${project#*=}" "$HOME/Projects/${project%%=*}"
done
