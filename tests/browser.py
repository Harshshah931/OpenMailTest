"""Browser integration checks. Requires playwright and Chromium; tests synthetic data only."""
import os, subprocess, tempfile, time, urllib.request, sys, shutil, re, json, base64
from pathlib import Path
from playwright.sync_api import sync_playwright, expect
root=Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as temp:
    port='18765'; url='http://127.0.0.1:'+port
    env={**os.environ,'OMT_DEV_DIR':temp,'OMT_DEV_PORT':port}
    def start():
        p=subprocess.Popen(['node','scripts/dev-server.cjs'],cwd=root,env=env,stdout=subprocess.PIPE,stderr=subprocess.PIPE)
        for _ in range(60):
            try:
                with urllib.request.urlopen(url,timeout=.2): return p
            except OSError: time.sleep(.15)
        p.terminate(); raise RuntimeError('Dev server did not start')
    server=start()
    try:
        with sync_playwright() as pw:
            executable=os.environ.get('OMT_CHROMIUM') or shutil.which('chromium')
            browser=pw.chromium.launch(executable_path=executable,headless=True)
            page=browser.new_page(viewport={'width':1460,'height':940})
            errors=[]; requests=[]
            page.on('pageerror',lambda e:errors.append(str(e)))
            page.on('request',lambda r:requests.append(r.url))
            offline=os.environ.get('OMT_OFFLINE_DOCUMENT')=='1'
            def load():
                if not offline: page.goto(url); return
                html=(root/'ui/index.html').read_text().replace('<link rel="stylesheet" href="app.css">','<style>'+(root/'ui/app.css').read_text()+'</style>').replace('<script type="module" src="app.js"></script>','')
                html=html.replace('src="icon.png"','src="data:image/png;base64,'+base64.b64encode((root/'ui/icon.png').read_bytes()).decode()+'"')
                page.set_content(html)
                engine=(root/'ui/engine.js').read_text().replace('export ','')
                compose=(root/'ui/compose.js').read_text().replace('export ','')
                history=(root/'ui/history.js').read_text().replace('export ','')
                app=re.sub(r'^import .*?;','',(root/'ui/app.js').read_text(),flags=re.M)
                page.evaluate("() => {window.omt={call:(method,...args)=>window.coreCall(method,args),info:async()=>({version:'0.5.0',platform:'offline browser document',packaged:false,updateConfigured:false}),checkUpdates:async()=>({status:'unconfigured'}),askLocal:async()=>{throw Error('Not available in offline document test')}};}")
                page.evaluate('() => {'+engine+'\n'+compose+'\n'+history+'\n'+app+'\n}')
            if offline:
                bridge=urllib.request.urlopen(url+'/dev-bridge.js').read().decode()
                token=re.search(r"[a-f0-9]{64}",bridge).group(0)
                def call_core(method,args):
                    req=urllib.request.Request(url+'/api',data=json.dumps({'method':method,'args':args}).encode(),headers={'Origin':url,'X-OMT-Token':token,'Content-Type':'application/json'})
                    with urllib.request.urlopen(req) as resp: return json.load(resp)['data']
                page.expose_function('coreCall',call_core)
            load(); page.locator('#emptyNew').click();page.locator('#modal input').fill('QA email');page.locator('#newMode').select_option('developer');page.locator('#modalActions').get_by_text('Save',exact=True).click();page.locator('#source').wait_for()
            page.frame_locator('#previewFrame').get_by_text('Welcome aboard!').wait_for()
            # Verify CSS made it into the isolated iframe.
            assert page.frame_locator('#previewFrame').locator('body').evaluate('(e)=>getComputedStyle(e).backgroundColor')=='rgb(240, 244, 246)'
            source='<html><body><h1>QA fixture</h1><img src="https://example.invalid/tracker.png"><script>window.parent.postMessage("BAD", "*")</script><div style="display:flex">Content</div><a href="javascript:alert(1)">link</a></body></html>'
            page.locator('#source').fill(source);expect(page.locator('#saved')).to_have_text('Saved on device');page.frame_locator('#previewFrame').get_by_text('QA fixture').wait_for();assert page.frame_locator('#previewFrame').locator('script').count()==0;assert page.frame_locator('#previewFrame').locator('a').get_attribute('href') is None;assert page.frame_locator('#previewFrame').locator('img').get_attribute('src') is None
            page.locator('#profile').select_option('outlook');page.get_by_text('Flexbox or grid layout',exact=True).wait_for();page.get_by_label('Filter findings by severity').select_option('error');assert page.locator('.finding .severity:not(.error)').count()==0;page.get_by_label('Filter findings by severity').select_option('all');assert page.frame_locator('#previewFrame').locator('div').evaluate('(e)=>getComputedStyle(e).display')=='block'
            page.locator('#device').select_option('mobile');assert page.locator('#previewFrame').evaluate('(e)=>e.clientWidth')==375
            page.locator('#dark').click();assert page.frame_locator('#previewFrame').locator('body').evaluate('(e)=>getComputedStyle(e).backgroundColor')=='rgb(24, 32, 42)'
            page.locator('#analyze').click();page.get_by_text('Analysis report saved',exact=True).wait_for();page.locator('[data-tab=reports]').click();page.get_by_text('findings · outlook',exact=False).wait_for()
            page.locator('[data-tab=assistant]').click();page.locator('#detail textarea').fill('Explain Outlook');page.get_by_text('Ask offline',exact=True).click();page.get_by_text('Offline rule-based review',exact=False).wait_for()
            page.locator('#snapshot').click();page.locator('#modal input').fill('QA saved version');page.locator('#modalActions').get_by_text('Save',exact=True).click();page.locator('[data-tab=versions]').click();page.get_by_text('QA saved version',exact=True).wait_for()
            if offline:
                page.goto('about:blank');load()
            else:page.reload()
            page.locator('#source').wait_for();assert page.locator('#source').input_value()==source;assert page.locator('#profile').input_value()=='outlook';assert page.locator('#device').input_value()=='mobile';assert page.locator('#dark').inner_text()=='☀ Light'
            page.locator('[data-tab=assistant]').click();page.get_by_text('Explain Outlook',exact=True).wait_for()
            page.locator('#new').click();page.locator('#modal input').fill('Second email');page.locator('#newMode').select_option('developer');page.locator('#modalActions').get_by_text('Save',exact=True).click();page.locator('#title').get_by_text('Second email',exact=True).wait_for();page.locator('#history').get_by_text('QA email',exact=False).click();expect(page.locator('#title')).to_have_text('QA email');assert page.locator('#source').input_value()==source
            page.locator('[data-tab=issues]').click();page.locator('.finding').filter(has_text='Document language is missing').get_by_text('Apply fix').click();page.locator('#modal input').fill('en');page.locator('#modalActions').get_by_text('Apply',exact=True).click();expect(page.locator('#source')).to_have_value(re.compile(r'<html lang="en">'));expect(page.locator('#modal')).not_to_be_visible();page.locator('#search').fill('Second');expect(page.locator('#history button')).to_have_count(1);page.locator('#search').fill('')
            assert not any('example.invalid' in r for r in requests),requests
            assert not errors,errors
            # Screenshot only a clean, synthetic workspace for handoff.
            page.locator('#history').get_by_text('Second email',exact=False).click();expect(page.locator('#title')).to_have_text('Second email');page.locator('#settings').click();page.get_by_label('App theme').select_option('light');expect(page.locator('body')).to_have_class('light');page.get_by_label('App theme').select_option('dark');expect(page.locator('body')).not_to_have_class('light');page.locator('#modalActions').get_by_text('Done',exact=True).click();page.locator('#source').focus();page.keyboard.press('Control+s');page.get_by_text('Draft saved on device',exact=True).wait_for();page.locator('#profile').select_option('generic');page.locator('#device').select_option('desktop');page.locator('[data-tab=issues]').click();page.wait_for_timeout(250)
            # Fit mode preserves the true CSS viewport and shows the full frame at narrow sizes.
            page.set_viewport_size({'width': 1150,'height': 780})
            page.wait_for_timeout(250)
            assert page.locator('#previewFrame').evaluate('(e)=>e.clientWidth')==640
            assert page.locator('#frameStage').evaluate('(e)=>e.getBoundingClientRect().width') <= page.locator('.preview-area').evaluate('(e)=>e.clientWidth-20')
            assert page.locator('#zoomLabel').inner_text()!='100%'
            assert page.locator('.preview-area').evaluate('(e)=>e.scrollWidth <= e.clientWidth+1')
            page.locator('#fit').click();expect(page.locator('#zoomLabel')).to_have_text('100%')
            assert page.locator('#frameStage').evaluate('(e)=>e.getBoundingClientRect().width')==640
            page.locator('#fit').click()
            page.locator('#wrap').click();assert page.locator('#source').evaluate('(e)=>getComputedStyle(e).whiteSpace')=='pre-wrap'
            page.locator('#wrap').click();assert page.locator('#source').evaluate('(e)=>getComputedStyle(e).whiteSpace')=='pre'
            page.set_viewport_size({'width': 390,'height': 844});page.wait_for_timeout(250)
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth')
            if os.environ.get('OMT_MOBILE_SCREENSHOT'):
                page.locator('#previewFrame').scroll_into_view_if_needed();page.frame_locator('#previewFrame').get_by_text('Welcome aboard!').wait_for();page.wait_for_timeout(400);page.screenshot(path=os.environ['OMT_MOBILE_SCREENSHOT'],full_page=True)
            page.set_viewport_size({'width':1460,'height':940});page.wait_for_timeout(250)
            page.evaluate('window.scrollTo(0,0)')
            assert not errors,errors
            if os.environ.get('OMT_SCREENSHOT'):page.screenshot(path=os.environ['OMT_SCREENSHOT'],full_page=True)
            # New authoring modes, safe content and persistence.
            page.locator('#new').click();page.locator('#modal input').fill('Composer QA');page.locator('#modalActions').get_by_text('Save',exact=True).click();expect(page.locator('#editorTitle')).to_have_text('Email composer')
            page.get_by_label('Email template').select_option('internship');page.get_by_text('Use template',exact=True).click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Internship inquiry — [Role]')
            page.get_by_label('Subject',exact=True).fill('Interview follow-up');page.locator('#undoDraft').click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Internship inquiry — [Role]');page.locator('#redoDraft').click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Interview follow-up');page.get_by_label('Message',exact=True).fill('Hello Alex,\n\nThank you for your time. <script>literal</script>\n\nBest,\nSam');expect(page.locator('#saved')).to_have_text('Saved on device');page.frame_locator('#previewFrame').get_by_text('Thank you for your time.',exact=False).wait_for();assert page.frame_locator('#previewFrame').locator('script').count()==0
            page.get_by_label('Message',exact=True).fill('Hello Alex,\n\nThank you for taking the time to speak with me about the software engineering internship. I enjoyed learning about your team.\n\nCould you please share the next steps in the interview process?\n\nBest regards,\nSam');expect(page.locator('#saved')).to_have_text('Saved on device');page.locator('[data-tab=assistant]').click();page.locator('#detail textarea').fill('Review this message');page.get_by_text('Ask offline',exact=True).click();page.get_by_text('Offline writing review',exact=False).wait_for();page.locator('[data-mode=developer]').click();expect(page.locator('#source')).to_be_visible();assert page.locator('#lineNumbers').inner_text().startswith('1');page.locator('[data-mode=plain]').click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Interview follow-up');page.locator('[data-tab=issues]').click();page.evaluate('window.scrollTo(0,0)');page.wait_for_timeout(250)
            if os.environ.get('OMT_COMPOSE_SCREENSHOT'):page.screenshot(path=os.environ['OMT_COMPOSE_SCREENSHOT'],full_page=True)
            page.locator('#new').click();page.locator('#modal input').fill('Visual QA');page.locator('#newMode').select_option('visual');page.locator('#modalActions').get_by_text('Save',exact=True).click();expect(page.locator('#editorTitle')).to_have_text('Visual builder')
            page.locator('#canvasEdit').click();expect(page.locator('#editCanvas')).to_be_visible();expect(page.locator('#frameStage')).not_to_be_visible();page.get_by_label('Canvas heading 1').fill('Canvas edit');expect(page.get_by_label('Block 1 text')).to_have_value('Canvas edit');
            if os.environ.get('OMT_CANVAS_SCREENSHOT'):page.screenshot(path=os.environ['OMT_CANVAS_SCREENSHOT'])
            page.locator('#undoDraft').click();expect(page.get_by_label('Canvas heading 1')).to_have_value('Welcome aboard!');page.locator('#canvasEdit').click();expect(page.frame_locator('#previewFrame').locator('h1')).to_have_text('Welcome aboard!');page.get_by_text('Design styles',exact=True).click();page.get_by_label('Font',exact=True).select_option('Georgia');expect(page.frame_locator('#previewFrame').locator('body')).to_have_css('font-family','Georgia, serif');page.get_by_label('Alignment',exact=True).select_option('center');expect(page.frame_locator('#previewFrame').locator('h1').locator('..')).to_have_css('text-align','center');page.locator('#undoDraft').click();page.locator('#undoDraft').click();expect(page.frame_locator('#previewFrame').locator('body')).to_have_css('font-family','Arial, sans-serif');page.get_by_label('Block 1 text').fill('Launch day!');page.locator('#undoDraft').click();expect(page.get_by_label('Block 1 text')).to_have_value('Welcome aboard!');page.locator('#redoDraft').click();expect(page.get_by_label('Block 1 text')).to_have_value('Launch day!');page.locator('#designTemplates').click();expect(page.locator('.template-card')).to_have_count(4);
            if os.environ.get('OMT_TEMPLATE_SCREENSHOT'):page.screenshot(path=os.environ['OMT_TEMPLATE_SCREENSHOT'])
            page.locator('.template-card').filter(has_text='Newsletter').click();page.get_by_text('Use template',exact=True).click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Your monthly update');page.locator('#undoDraft').click();expect(page.get_by_label('Block 1 text')).to_have_value('Launch day!');page.locator('[data-tab=versions]').click();expect(page.locator('#detail')).to_contain_text('Before applying Newsletter template');page.locator('[data-tab=issues]').click();page.locator('.drag-handle').nth(1).scroll_into_view_if_needed();page.locator('.drag-handle').first.scroll_into_view_if_needed();a=page.locator('.drag-handle').first.bounding_box();b=page.locator('.drag-handle').nth(1).bounding_box();page.mouse.move(a['x']+a['width']/2,a['y']+a['height']/2);page.mouse.down();page.mouse.move(b['x']+b['width']/2,b['y']+b['height']/2,steps=12);page.mouse.up();expect(page.locator('.drag-handle').nth(1)).to_contain_text('heading');page.get_by_label('Move block 2 up').click();page.locator('#dark').click();expect(page.frame_locator('#previewFrame').locator('h1')).to_have_css('color','rgb(229, 231, 235)');expect(page.frame_locator('#previewFrame').locator('p')).to_have_css('color','rgb(229, 231, 235)');expect(page.frame_locator('#previewFrame').locator('a')).to_have_css('color','rgb(24, 32, 42)');expect(page.frame_locator('#previewFrame').locator('a')).to_have_css('background-color','rgb(130, 220, 208)');page.locator('#dark').click();page.get_by_text('+ Divider',exact=True).click();expect(page.locator('.design-block')).to_have_count(4);page.get_by_label('Move block 4 up').click();expect(page.locator('.drag-handle').nth(2)).to_contain_text('divider');page.get_by_label('Move block 3 down').click();expect(page.locator('.drag-handle').nth(3)).to_contain_text('divider');page.get_by_label('Remove block 4').click();expect(page.locator('.design-block')).to_have_count(3);page.get_by_text('+ Space',exact=True).click();expect(page.locator('.design-block')).to_have_count(4);page.get_by_label('Move block 4 up').click();page.get_by_label('Move block 3 up').click();expect(page.locator('.drag-handle').nth(1)).to_contain_text('spacer');page.get_by_label('Remove block 2').click();expect(page.locator('.design-block')).to_have_count(3)
            page.get_by_label('Button link').fill('javascript:alert(1)');page.frame_locator('#previewFrame').get_by_text('invalid link',exact=False).wait_for();assert page.frame_locator('#previewFrame').locator('a').count()==0;page.get_by_label('Button link').fill('https://example.com');page.get_by_text('+ Image',exact=True).click();expect(page.locator('.design-block')).to_have_count(4);page.get_by_label('Choose local image').set_input_files({'name':'test.png','mimeType':'image/png','buffer':(root/'ui/icon.png').read_bytes()});expect(page.locator('.block-thumb')).to_be_visible();page.get_by_label('Image alt text').fill('Synthetic test icon');page.frame_locator('#previewFrame').locator('img[alt="Synthetic test icon"]').wait_for();page.get_by_label('Remove block 4').click();expect(page.locator('.design-block')).to_have_count(3);page.frame_locator('#previewFrame').get_by_text('Launch day!',exact=True).wait_for();expect(page.locator('#saved')).to_have_text('Saved on device');page.locator('#focusPreview').click();expect(page.locator('.editor')).not_to_be_visible();page.locator('#focusPreview').click();expect(page.locator('.editor')).to_be_visible();page.locator('#toggleHistory').click();expect(page.locator('.sidebar')).not_to_be_visible();page.locator('#toggleHistory').click();expect(page.locator('.sidebar')).to_be_visible()
            page.evaluate('window.scrollTo(0,0)');page.wait_for_timeout(250)
            if os.environ.get('OMT_VISUAL_SCREENSHOT'):page.screenshot(path=os.environ['OMT_VISUAL_SCREENSHOT'],full_page=True)
            page.locator('#device').select_option('mobile');page.locator('#dark').click();expect(page.frame_locator('#previewFrame').locator('h1')).to_have_css('color','rgb(229, 231, 235)');
            if os.environ.get('OMT_DARK_SCREENSHOT'):page.screenshot(path=os.environ['OMT_DARK_SCREENSHOT'],full_page=True)
            page.locator('#dark').click()
            if offline:page.goto('about:blank');load()
            else:page.reload()
            expect(page.locator('#editorTitle')).to_have_text('Visual builder');expect(page.get_by_label('Block 1 text')).to_have_value('Launch day!');page.locator('#history').get_by_text('Composer QA',exact=False).click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Interview follow-up');page.locator('[data-tab=assistant]').click();page.get_by_text('Review this message',exact=True).wait_for()
            page.locator('[data-mode=visual]').click();page.get_by_text('Start new draft',exact=True).click();expect(page.locator('#editorTitle')).to_have_text('Visual builder');page.locator('[data-tab=versions]').click();row=page.locator('.item').filter(has_text='Before switching editing mode');row.get_by_text('Restore',exact=True).click();page.locator('#modalActions').get_by_text('Restore',exact=True).click();expect(page.get_by_label('Subject',exact=True)).to_have_value('Interview follow-up');page.locator('#analyze').click();expect(page.get_by_text('Writing review · rule-based',exact=True)).to_be_visible();page.locator('[data-tab=reports]').click();page.locator('.item').first.get_by_text('View',exact=True).click();expect(page.locator('#modalBody')).to_contain_text('writingReview');page.locator('#modalActions').get_by_text('Close',exact=True).click()
            page.set_viewport_size({'width':390,'height':844});page.wait_for_timeout(250);assert page.evaluate('document.documentElement.scrollWidth <= innerWidth');assert not errors,errors
            # Test real emulated touch input (not a desktop click) and reduced motion.
            page=browser.new_page(viewport={'width':820,'height':1050},has_touch=True,is_mobile=True,reduced_motion='reduce')
            if offline:page.expose_function('coreCall',call_core)
            load();expect(page.locator('#history')).to_be_visible();page.locator('#history').get_by_text('Visual QA',exact=False).tap();expect(page.locator('#editorTitle')).to_have_text('Visual builder');
            assert page.locator('#new').evaluate('(e)=>e.getBoundingClientRect().height')>=44
            assert page.locator('#new').evaluate('(e)=>getComputedStyle(e).transitionDuration')=='0s'
            page.get_by_label('Move block 2 up').tap();expect(page.locator('.drag-handle').first).to_contain_text('text');page.get_by_label('Move block 1 down').tap();expect(page.locator('.drag-handle').first).to_contain_text('heading')
            # CDP touchscreen drag between visible adjacent blocks.
            page.locator('.drag-handle').nth(1).scroll_into_view_if_needed();page.locator('.drag-handle').nth(0).scroll_into_view_if_needed();a=page.locator('.drag-handle').nth(0).bounding_box();b=page.locator('.drag-handle').nth(1).bounding_box();assert a and b
            sx=a['x']+a['width']/2;sy=a['y']+a['height']/2;ex=b['x']+b['width']/2;ey=b['y']+b['height']/2
            cdp=page.context.new_cdp_session(page);cdp.send('Input.dispatchTouchEvent',{'type':'touchStart','touchPoints':[{'x':sx,'y':sy}]})
            for i in range(1,9):cdp.send('Input.dispatchTouchEvent',{'type':'touchMove','touchPoints':[{'x':sx+(ex-sx)*i/8,'y':sy+(ey-sy)*i/8}]})
            cdp.send('Input.dispatchTouchEvent',{'type':'touchEnd','touchPoints':[]});expect(page.locator('.drag-handle').nth(1)).to_contain_text('heading');expect(page.locator('#saved')).to_have_text('Saved on device')
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth');assert not errors,errors
            browser.close()
        print('Browser integration checks passed: editor, sandbox, source CSS, remote blocking, profiles, responsive width, dark mode, reports, assistant, snapshots, reload, history/search, severity filter, theme, keyboard save, preview fit, line wrap, compact layout, all three authoring modes, Unicode/literal markup safety, template, writing review, drag and keyboard block order, embedded raster, unsafe link rejection, focus mode, sidebar collapse, mode persistence, safe mode conversion and restore, generated dark-mode foreground/background colors, touch controls, touch drag, reduced motion, composer undo/redo, visual undo/redo, template gallery and safety revision, safe canvas editing, style controls and undo.')
    finally:
        server.terminate(); server.wait(timeout=5)
