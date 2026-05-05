# Fill Forms for Existing Rows in Grist

This allows collecting form responses analogous to
[Grist Forms](https://www.getgrist.com/forms/), with the main difference
being that this focuses on adding data to an existing row, whereas Grist's
built-in forms appear to focus on adding new rows. Accordingly, this can
show data existing in the row to the user, to help them answer.

It is a Flask app that serves public URLs of the form `https://HOSTNAME/form/NAME/KEY`,
rendering HTML forms based on a template (identified by `NAME`),
populated from an existing row (identified by `KEY`), and writing changes
back through the Grist REST API.

- Forms are configured in a YAML file. See [`config.yml`](config.yml)
  for an example. 
- Multiple forms can be configured by `NAME`, 
  this is the identifier under `forms`.
  This appears in the URL as `https://HOSTNAME/form/NAME/KEY`.
- The configured `key_column` identifies the column being searched
  for `KEY`. This identifies the row being edited and is expected
  to be unique.
- Forms have a Markdown header which is expanded as a 
  [Jinja](https://jinja.palletsprojects.com/) templates.
  Column values for the selected row are available as variables.
- Forms can optionally send a notification email when submitted.
  This email is likewise expanded as a Jinja template, and
  its sending can be made contingent on user-submitted data.
- Right now, only two form widgets are supported: `text` and `yesno`.
  There is no form validation beyond marking some fields optional.
- The UI is moderately pleasant-to-look-at Bootstrap 5.

Forms are public and require no authentication beyond knowledge of the `KEY`.


## Setup

1. Get an [API key](https://support.getgrist.com/rest-api/#authentication) for your Grist account and save it to a file,
e.g. `.secrets/api-key`.

1. Write a secret key for the Flask app to a file, e.g. `echo "CHANGE_ME" > .secrets/flask-key`.

1. Copy `template.env` to `.env` and fill in the values. The `dev.sh` script will load these variables into the environment when running the app locally. For production, you can set these environment variables in your deployment configuration.

1. Customize the form configuration in your `config.yml`.


## Development

To run, first run `uv sync` (see [uv docs](https://docs.astral.sh/uv/)), then run `./dev.sh`.

Go to `http://127.0.0.1:5000/form/NAME/KEY` where `NAME` matches a form name in your `config.yml` (e.g. `example-form`) and `KEY` is an existing value in the `key_column` of your configured table, and you should see the form. Fill it out and submit, and you should see the changes reflected in Grist.

Generalize/deploy from there.

## UWSGI config for deployment

```
[uwsgi]
plugins = python311
socket = /tmp/uwsgi-grist-fill.sock

env = GRIST_FILLFORM_CONFIG=/home/grist-fill/grist-fill-form/config.yml
env = SECRET_KEY=CHANGE_ME

chdir = /home/grist-fill/grist-fill-form
module=fillform.app:app
uid = grist-fill
gid = grist-fill
need-app = 1
workers = 1
virtualenv=/home/grist-fill/grist-fill-form/.venv
buffer-size = 16384
```
