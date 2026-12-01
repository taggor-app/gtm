# Taggor tag template for Google Tag Manager

This template loads the [Taggor](https://taggor.dev/) script of one site through Google Tag Manager, so the
components published to that site appear on the pages where the tag fires. It needs no Custom HTML tag, which
makes it usable in containers that do not allow Custom HTML.

## What the tag does

The tag has one field, the **Site key**. When it fires, it checks that the value has the shape of a site key
(`st_` followed by 10 characters, each a lowercase letter or a digit from 2 to 7) and adds one script to the
page:

```
https://cdn.taggorcdn.com/s/<site key>.js
```

A value of any other shape adds nothing, and the tag reports a failure to Tag Manager.

## Permissions

| Permission      | Scope                           | Why                                                   |
| --------------- | ------------------------------- | ----------------------------------------------------- |
| Injects scripts | `https://cdn.taggorcdn.com/s/*` | The Taggor script of the site. No other address.      |
| Logs to console | Debug and preview mode only     | Says why nothing was loaded when the key is not valid |

The tag reads nothing from the page, sets no cookie and sends no data of its own.

## Use

1. In Tag Manager, open **Templates**, **Search Gallery**, and add **Taggor**.
2. Create a tag of the type **Taggor** and paste the site key of the environment the website belongs to: the
   production key on the live website, the staging key on a test copy.
3. Choose the trigger **All Pages** (or the pages that hold components), check the tag in preview mode and
   publish the container.

The component's tag still has to be in the page's own HTML; Tag Manager loads the script and does not place
components. The full guide is at <https://taggor.dev/docs/platforms/google-tag-manager/>.

If the website restricts custom templates with a
[policy](https://developers.google.com/tag-platform/tag-manager/templates/policies), allow `inject_script` for
`https://cdn.taggorcdn.com/s/*`.

## Tests

The template carries its tests: open it in the Template Editor, choose the **Tests** tab and press **Run
tests**. They cover a valid site key, a script that fails to load, and every kind of value that is refused.

## License

Apache License 2.0, see [LICENSE](LICENSE).
