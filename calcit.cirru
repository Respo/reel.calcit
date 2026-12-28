
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |reel
  :entries $ {}
    :default $ {} (:init-fn 'reel.app.main/main!) (:reload-fn 'reel.app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'reel.app.updater/Op
    :test $ {} (:description "|Pure typed Reel native regression") (:init-fn 'reel.test-typed/main!) (:reload-fn 'reel.test-typed/main!) (:target :native)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'reel.app.updater/Op
  :files $ {}
    'reel.app.comp.container $ %{} 'FileEntry
      :defs $ {} $ 'comp-container
        %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ bind-reel-states reel $ fn (cursor next-state)
                  fn-type $ Fn (List respo.schema/CoordKey) String $ -> reel.app.updater/Op
                  reel.app.updater/Op :states cursor next-state
              div
                {} $ :class-name css/global
                comp-todolist (>> states :todolist) (reel.app.updater/read-tasks store)
                comp-typed-reel (>> states :reel) reel ({}) on-control
          :schema $ quote $ Fn
            reel.typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :state
            :open :decode
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.app.comp.container $ :require
          respo.util.format :refer $ hsl
          reel.style :as css
          respo.core :refer $ defcomp <> >> div span
          respo.css :refer $ defstyle
          respo.comp.space :refer $ =<
          reel.comp.reel :refer $ comp-typed-reel
          reel.app.comp.todolist :refer $ comp-todolist
          reel.typed :refer $ bind-reel-states
    'reel.app.comp.task $ %{} 'FileEntry
      :defs $ {}
        'comp-task $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-task (task)
            div
              {} $ :style style-container
              div $ {} (:class-name css-done)
                :style $ if (:done? task)
                  Some $ {} $ :background-color (hsl 42 100 60)
                  , None
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn reel.app.updater/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ reel.app.updater/Op :task/toggle $ :id task
              space-x 8
              input $ {} (:placeholder "|Content of task") (:class-name css/input)
                :value $ :text task
                :on-input $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn reel.app.updater/Op (-> Unit) (:features :io :state)
                    -> Unit
                    :features :io :state
                  d! $ reel.app.updater/Op :task/edit (:id task) (event-value e)
              space-x 8
              button
                {} (:class-name css/button)
                  :style $ {}
                    :background-color $ hsl 6 100 60
                    :color :white
                    :border :none
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn reel.app.updater/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    d! $ reel.app.updater/Op :task/remove $ :id task
                <> |Remove
          :schema $ quote $ Fn reel.app.updater/Task (-> respo.schema/Component)
        'css-done $ %{} 'CodeEntry
          :code $ quote $ defstyle css-done
            {} $ |$0 $ {} (:width 32) (:height 32) (:display :inline-block)
              :background-color $ hsl 220 100 76
              :cursor :pointer
          :schema $ quote String
        'style-container $ %{} 'CodeEntry
          :code $ quote $ def style-container
            {} (:margin "|8px 0") (:height |32px)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.app.comp.task $ :require
          respo.core :refer $ defcomp <> div button input event-value
          respo.css :refer $ defstyle
          respo.util.format :refer $ hsl
          respo.comp.space :refer $ space-x
          reel.style :as css
    'reel.app.comp.todolist $ %{} 'FileEntry
      :defs $ {}
        'comp-todolist $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-todolist (states tasks)
            let
                draft-slot $ use-state states String |
                state $ .get draft-slot
              div
                {} $ :class-name $ str-spaced css/fullscreen css-container
                div ({})
                  input $ respo.schema/DomProps :placeholder (Some "|Task to add...") :value (Some state) :class-name (Some css/input) :on-input
                    Some $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      .set! draft-slot (event-value e) d!
                    , :on-keydown $ Some
                      fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn *dispatch-op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        if
                          =
                            :key $ keyboard-info e
                            , |Enter
                          do
                            d! $ reel.app.updater/Op :task/add state
                            .reset! draft-slot d!
                        , &unit
                  space-x 8
                  button
                    respo.schema/DomProps :class-name (Some css/button) :on-click $ Some $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ reel.app.updater/Op :task/add state
                      .reset! draft-slot d!
                    <> |Add
                  space-x 8
                  button $ respo.schema/DomProps :inner-text (Some |Try) :class-name (Some css/button) :on-click $ Some
                    fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn *dispatch-op (-> Unit) (:features :io :state)
                        -> Unit
                        :features :io :state
                      d! $ reel.app.updater/Op :try
                        {}
                          :a $ [] :b :w
                          :c $ {} $ :d :e
                        {}
                          :a $ [] :b :w
                          :c $ {} $ :d :e
                      , &unit
                keyed-> ({})
                  -> tasks $ map $ fn (task)
                    keyed-component (:id task) (comp-task task)
          :schema $ quote $ Fn respo.schema/States (List reel.app.updater/Task) (-> respo.schema/Component)
        'css-container $ %{} 'CodeEntry
          :code $ quote $ defstyle css-container
            {} $ |$0 $ {} (:padding 8) (:overflow :auto)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.app.comp.todolist $ :require
          respo.core :refer $ defcomp <> div span button input keyed-> keyed-component event-value keyboard-info
          respo.css :refer $ defstyle
          respo.comp.space :refer $ space-x
          reel.style :as css
          reel.app.comp.task :refer $ comp-task
          respo.hooks :refer $ use-state
    'reel.app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel (typed/new-reel reel.app.updater/initial-store)
          :schema $ quote $ Ref
            typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
        'apply-control-op $ %{} 'CodeEntry
          :code $ quote $ defn apply-control-op (op)
            match (reel.app.updater/decode-op op)
              (:some checked)
                typed/record-op updater
                  assert-type @*reel $ typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
                  , checked (generate-id!)
                    :timestamp $ host/date-now-snapshot
              (:none)
                do
                  host/console-warn! $ str "|Unknown op" op
                  , @*reel
          :schema $ quote $ Fn reel.app.updater/Op
            -> $ typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
            :features :state
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op) (println |Dispatch! op)
            reset! *reel $ apply-control-op op
            render-app!
            , &unit
          :schema $ quote $ Fn reel.app.updater/Op (-> Unit) (:features :io :js-ffi :state)
        'get-mount-target $ %{} 'CodeEntry
          :code $ quote $ defn get-mount-target ()
            match (dom/query-selector |.app)
              (:some el) el
              (:none) (raise "|Mount target .app not found")
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! () (calcit.js/load-console-formatter!) (render-app!)
            let
                toggle! $ fn ()
                  fn-type $ Fn $ -> Unit
                  println |Dispatch! :reel/toggle
                  reset! *reel $ typed/apply-control updater
                    assert-type @*reel $ typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
                    typed/Control :toggle
                  render-app!
                  , &unit
              listen-devtools-toggle! |k toggle!
              toggle!
            println "|App started!"
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target (get-mount-target)
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :doc "|Apply a devtools Control to the Reel state; comp-reel calls it instead of dispatching :reel/* events."
          :code $ quote $ defn on-control! (control) (println |Control! control)
            reset! *reel $ typed/apply-control updater
              assert-type @*reel $ typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
              , control
            render-app!
            , &unit
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! ()
            if (js-nullish? build-errors)
              do (clear-cache!)
                let
                    refreshed $ typed/refresh updater
                      assert-type @*reel $ typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
                      , reel.app.updater/initial-store
                  reset! *reel $ assert-type refreshed $ typed/State reel.app.updater/Op (Map Tag reel.app.updater/DemoStoreField)
                render-app!
                let
                    notify! $ js-cast hud! $ Fn String String (-> Unit) (:features :io :js-ffi)
                  notify! |ok~ |Ok
              let
                  notify! $ js-cast hud! $ Fn String JsObject (-> Unit) (:features :io :js-ffi)
                notify! |error build-errors
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container
                assert-type @*reel $ typed/State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
                , on-control!
              , dispatch!
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          reel.app.comp.container :refer $ comp-container
          reel.util :refer $ listen-devtools-toggle!
          reel.schema :as schema
          reel.app.updater :refer $ updater
          |./calcit.build-errors :default build-errors
          |bottom-tip :default hud!
          reel.typed :as typed
          js-ffi.shared :as host
          respo.ffi.browser :as dom
    'reel.app.updater $ %{} 'FileEntry
      :defs $ {}
        'DemoStoreField $ %{} 'CodeEntry
          :code $ quote $ defunion DemoStoreField (List Task) (Map respo.schema/CoordKey StateTree)
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :doc "|Dispatch operations for the demo app. The :states payload is the text input String; Reel controls use the separate on-control callback."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) String
            :task/add String
            :task/toggle String
            :task/edit String String
            :task/remove String
            :try (Map Tag TryValue) (Map Tag TryValue)
          :schema $ quote EnumDef
        'StateTree $ %{} 'CodeEntry
          :code $ quote $ defunion StateTree String (Map respo.schema/CoordKey StateTree)
          :schema $ quote UnionDef
        'Task $ %{} 'CodeEntry
          :code $ quote $ defstruct Task (:id String) (:text String) (:done? Bool)
          :schema $ quote StructDef
        'TryValue $ %{} 'CodeEntry
          :code $ quote $ defunion TryValue (List Tag) (Map Tag Tag)
          :schema $ quote UnionDef
        'decode-op $ %{} 'CodeEntry
          :code $ quote $ defn decode-op (raw)
            match raw
              (:states v0 v1)
                Some $ Op :states
                  decode-map-as v0 $ List respo.schema/CoordKey
                  , v1
              (:task/add v0)
                Some $ Op :task/add $ decode-map-as v0 String
              (:task/toggle v0)
                Some $ Op :task/toggle $ decode-map-as v0 String
              (:task/edit v0 v1)
                Some $ Op :task/edit (decode-map-as v0 String) (decode-map-as v1 String)
              (:task/remove v0)
                Some $ Op :task/remove $ decode-map-as v0 String
              (:try v0 v1)
                Some $ Op :try
                  decode-map-as v0 $ Map Tag TryValue
                  decode-map-as v1 $ Map Tag TryValue
              _ None
          :schema $ quote $ Fn Op
            -> $ Option Op
        'initial-store $ %{} 'CodeEntry
          :code $ quote $ def initial-store
            {}
              :states $ {}
              :tasks $ []
          :schema $ quote $ Map Tag DemoStoreField
        'read-tasks $ %{} 'CodeEntry
          :doc "|Demo 的既有开放 Map 状态入口：逐项验证任务字段后进入闭合 Task 列表，兼容旧 Map 与 Struct 数据；不推断外部名义身份。"
          :code $ quote $ defn read-tasks (store)
            decode-map-as
              .map
                decode-map-as (reel.schema/require-field store :tasks) (List Dynamic)
                fn (raw)
                  match (try-struct->map raw)
                    (:some m) m
                    (:none) raw
              List Task
          :schema $ quote $ Fn (Map Tag Field)
            -> $ List Task
            :generics Field
            :open :decode
        'updater $ %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                .assoc store :states $ decode-map-as
                  update-state-tree
                    .unwrap-or (get store :states) ({})
                    , cursor s
                  Map respo.schema/CoordKey StateTree
              (:task/add text)
                .assoc store :tasks $ .append (read-tasks store) (Task :id op-id :text text :done? false)
              (:task/toggle id)
                .assoc store :tasks $ .map (read-tasks store)
                  fn (task)
                    if
                      = id $ :id task
                      .assoc task :done? $ not $ :done? task
                      , task
              (:task/edit id text)
                .assoc store :tasks $ .map (read-tasks store)
                  fn (task)
                    if
                      = id $ :id task
                      .assoc task :text text
                      , task
              (:task/remove id)
                .assoc store :tasks $ .filter (read-tasks store)
                  fn (task)
                    not= id $ :id task
              _ store
          :schema $ quote $ Fn (Map Tag DemoStoreField) Op String Number
            -> $ Map Tag DemoStoreField
          :tests $ []
            %{} 'TestEntry
              :name |demo-task-operations-preserve-id-order-and-input
              :code $ quote $ let
                  initial-store $ decode-map-as
                    {}
                      :states $ {}
                      :tasks $ []
                    Map Tag reel.app.updater/DemoStoreField
                  added $ updater initial-store (Op :task/add "|合成🐈") |id-031 100
                  second $ updater added (Op :task/add "|第二项") |id-032 101
                  toggled $ updater second (Op :task/toggle |id-031) |toggle 102
                  edited $ updater toggled (Op :task/edit |id-031 "|已编辑🐈") |edit 103
                  removed $ updater edited (Op :task/remove |id-031) |remove 104
                assert=
                  [] $ Task :id |id-031 :text "|合成🐈" :done? false
                  read-tasks added
                assert=
                  [] (Task :id |id-031 :text "|已编辑🐈" :done? true) (Task :id |id-032 :text "|第二项" :done? false)
                  read-tasks edited
                assert=
                  [] $ Task :id |id-032 :text "|第二项" :done? false
                  read-tasks removed
                assert= (read-tasks initial-store) ([])
              :tags $ #{} :unit
            %{} 'TestEntry (:name |demo-task-history-preserves-record-identities)
              :code $ quote $ let
                  initial-store $ decode-map-as
                    {}
                      :states $ {}
                      :tasks $ []
                    Map Tag reel.app.updater/DemoStoreField
                  initial-reel $ assert-type (reel.typed/new-reel initial-store)
                    reel.typed/State Op $ Map Tag DemoStoreField
                  added $ reel.typed/record-op updater initial-reel (reel.app.updater/Op :task/add "|原文") |stable-031 100
                  edited $ reel.typed/record-op updater added (reel.app.updater/Op :task/edit |stable-031 "|改写🐈") |edit-031 101
                  paused $ reel.typed/recall updater edited 0
                  queued $ reel.typed/record-op updater paused (reel.app.updater/Op :task/toggle |stable-031) |toggle-031 102
                  running $ reel.typed/resume updater queued
                  refreshed $ reel.typed/refresh updater running initial-store
                  without-add $ reel.typed/resume updater $ reel.typed/remove-current updater (reel.typed/recall updater running 1)
                assert= initial-store $ :store queued
                assert=
                  [] $ Task :id |stable-031 :text "|改写🐈" :done? true
                  read-tasks $ :store running
                assert= (:store running) (:store refreshed)
                assert= (:records running) (:records refreshed)
                assert= (:store running)
                  :store $ reel.typed/merge-reel updater running
                assert= ([])
                  read-tasks $ :store without-add
              :tags $ #{} :unit
            %{} 'TestEntry (:name |demo-string-state-preserves-cursor)
              :code $ quote $ let
                  initial $ decode-map-as
                    {}
                      :states $ {}
                      :tasks $ []
                    Map Tag reel.app.updater/DemoStoreField
                  cursor $ decode-map-as ([] :form |entry 2) (List respo.schema/CoordKey)
                  edited $ updater initial (Op :states cursor "|合成输入🐈") |edit 100
                  cleared $ updater edited (Op :states cursor |) |clear 101
                  read-cursor-data $ fn (store)
                    fn-type $ Fn (Map Tag DemoStoreField) (-> String)
                    let
                        states $ decode-map-as
                          .unwrap $ get store :states
                          Map respo.schema/CoordKey StateTree
                        form-branch $ decode-map-as
                          .unwrap $ get states :form
                          Map respo.schema/CoordKey StateTree
                        entry-branch $ decode-map-as
                          .unwrap $ get form-branch |entry
                          Map respo.schema/CoordKey StateTree
                        leaf $ decode-map-as
                          .unwrap $ get entry-branch 2
                          Map respo.schema/CoordKey StateTree
                      decode-map-as
                        .unwrap $ get leaf :data
                        , String
                assert= "|合成输入🐈" $ read-cursor-data edited
                assert= | $ read-cursor-data cleared
              :tags $ #{} :regression :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.app.updater $ :require
          respo.cursor :refer $ update-state-tree
    'reel.comp.records $ %{} 'FileEntry
      :defs $ {}
        'ActionEntryPart $ %{} 'CodeEntry
          :doc "|Member kinds of the existing index/Element list returned by render-action-item; this does not encode list length or positions."
          :code $ quote $ defunion ActionEntryPart Number respo.schema/Element
          :schema $ quote UnionDef
        'EnumTupleHost $ %{} 'CodeEntry
          :code $ quote $ deftrait EnumTupleHost
            :fields $ List respo.schema/StateValue
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'StyleDataValue $ %{} 'CodeEntry
          :doc "|Value kinds used by the existing style-data constant; the CSS map remains unchanged."
          :code $ quote $ defunion StyleDataValue Number Tag
          :schema $ quote UnionDef
        'comp-action $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-action (action)
            if (literal? action)
              <> $ str action
              if (enum? action)
                let
                    tag $ reel.util/enum-tag-text action
                    params $ enum-params action
                  div
                    {} $ :class-name css/row-middle
                    <> $ str tag
                    space-x 2
                    respo.core/create-keyed-element :div ({})
                      reel.util/map-indexed-dynamic params $ fn (idx item) (render-action-item idx item)
                <> $ str action
          :schema $ quote $ Fn T (-> respo.schema/Component) (:generics T) (:features :erased-cache :js-ffi) (:open :reflect)
        'comp-record-item $ %{} 'CodeEntry
          :doc "|接收展示入口已校验的历史 List；只在开放 action 的展示出口将缺失首项编码为原 nil。"
          :code $ quote $ defcomp comp-record-item (record pointed? idx on-control)
            div
              {} (:class-name css-record)
                :style $ if pointed?
                  {}
                    :background-color $ hsl 220 20 56
                    :color :white
                  {}
                :on-click $ reel.comp.records/control-handler (reel.typed/Control :recall idx) on-control
              ; <> $ to-lispy-string $ first record
              match (first record)
                (:some action) (comp-action action)
                (:none) (comp-action |)
          :schema $ quote $ Fn (List T) Bool Number
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :generics T
          :tests $ [] $ %{} 'TestEntry (:name |typed-record-and-mixed-action)
            :code $ quote $ let
                ignore-control $ fn (_)
                  fn-type $ Fn reel.typed/Control $ -> Unit
                  , &unit
                record $ assert-type ([] |typed-action |record-id) (List String)
                row $ comp-record-item record false 1 ignore-control
                pairs $ map-indexed ([] 7 9) render-action-item
                html $ respo.render.html/make-string $ comp-action (reel.typed/LegacyControlInput :mixed 7 |seven false)
              assert= true $ .includes? (respo.render.html/make-string row) |typed-action
              assert= 2 $ .len pairs
              assert= 1 $ :key $ .unwrap (last pairs)
              assert= true $ .includes? html |:mixed
              assert= true $ .includes? html |>7<
              assert= true $ .includes? html |seven
              assert= true $ .includes? html |false
            :tags $ #{} :js-only :unit
        'comp-records $ %{} 'CodeEntry
          :doc "|逐条校验历史 List；memo 保留原 false/0/空串等记录 key，整组渲染坐标由 data-list-> 适配。需在 managed memo 帧内建树。nil key 的原拒绝行为及 memo bypass 保留。"
          :code $ quote $ defcomp comp-records (records pointer on-control)
            div
              {} $ :class-name $ str-spaced css/font-code css-records
              respo.core/data-list-> ({})
                reel.util/map-indexed-dynamic
                  prepend records $ respo.schema/state-value $ [] :base :base :base
                  fn (idx record)
                    fn-type $ Fn Number respo.schema/StateValue $ -> (Tuple respo.schema/StateValue respo.schema/Component)
                    let
                        checked-record $ match record
                          (List xs) xs
                          _ $ raise "|Reel record must be a List"
                        pointed? $ = pointer $ Some idx
                      match (last checked-record)
                        (:some key)
                          [] key $ memo-comp-by key comp-record-item checked-record pointed? idx on-control
                        (:none) (raise "|Reel record cannot be empty")
          :schema $ quote $ Fn (List respo.schema/StateValue) (Option Number)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :erased-cache :js-ffi :state
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |legacy-record-keys-and-memo-identity)
              :code $ quote $ let
                  js-nil $ fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                  ignore-control $ fn (control)
                    fn-type $ Fn reel.typed/Control $ -> Unit
                    , &unit
                  element $ fn (node)
                    fn-type $ Fn respo.schema/RenderNode $ -> respo.schema/Element
                    match node
                      (:element value) value
                      _ $ raise |Expected-record-element
                  rows $ fn (records)
                    fn-type $ Fn (List respo.schema/StateValue)
                      -> $ List respo.schema/ChildPair
                    let
                        view $ comp-records records None ignore-control
                        root $ element $ .unwrap (:tree view)
                        list-pair $ .unwrap $ first (:children root)
                        list-element $ element $ .unwrap (:node list-pair)
                      :children list-element
                  component $ fn (pair)
                    fn-type $ Fn respo.schema/ChildPair $ -> respo.schema/Component
                    match
                      .unwrap $ :node pair
                      (:component value) value
                      _ $ raise |Expected-record-component
                  records $ []
                    respo.schema/state-value $ [] false
                    respo.schema/state-value $ [] 0
                    respo.schema/state-value $ [] |
                    respo.schema/state-value $ [] (js-nil) |nil-id 8
                    respo.schema/state-value $ [] :op |id 7
                respo.core/clear-cache!
                respo.memo/begin-memo-frame!
                let
                    first-rows $ rows records
                    next-rows $ rows records
                    empty-first $ memo-comp-by (js-nil) comp-record-item ([]) false 1 ignore-control
                    empty-next $ memo-comp-by (js-nil) comp-record-item ([]) false 1 ignore-control
                  assert=
                    [] (respo.memo/data-key :base) (respo.memo/data-key false) (respo.memo/data-key 0) (respo.memo/data-key |) (respo.memo/data-key 8) (respo.memo/data-key 7)
                    map first-rows $ fn (pair)
                      fn-type $ Fn respo.schema/ChildPair (-> Dynamic) (:open :decode)
                      :key pair
                  assert= 6 $ count first-rows
                  assert= true $ not $ identical? empty-first empty-next
                  assert= true $ identical?
                    component $ .unwrap $ get first-rows 1
                    component $ .unwrap $ get next-rows 1
                  assert= true $ identical?
                    component $ .unwrap $ get first-rows 2
                    component $ .unwrap $ get next-rows 2
                  assert= true $ identical?
                    component $ .unwrap $ get first-rows 3
                    component $ .unwrap $ get next-rows 3
                  assert= true $ identical?
                    component $ .unwrap $ get first-rows 4
                    component $ .unwrap $ get next-rows 4
                  assert= true $ identical?
                    component $ .unwrap $ get first-rows 5
                    component $ .unwrap $ get next-rows 5
                respo.memo/finish-memo-frame!
                respo.core/clear-cache!
                let
                    html $ respo.render.html/make-string $ respo.memo/with-memo-frame
                      fn () $ comp-records records None ignore-control
                  assert= true $ .includes? html "|<span data-comp=\"comp-action\"></span>"
                  assert= true $ .includes? html "|<span data-comp=\"comp-action\">false</span>"
                  assert= true $ .includes? html "|<span data-comp=\"comp-action\">0</span>"
                  assert= true $ .includes? html "|<span data-comp=\"comp-action\">:op</span>"
                assert=
                  respo.render.html/make-string $ comp-record-item ([]) false 1 ignore-control
                  respo.render.html/make-string $ comp-record-item
                    [] $ js-nil
                    , false 1 ignore-control
              :tags $ #{} :js-only :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-empty-record-tuple)
              :code $ quote $ let
                  ignore-control $ fn (control)
                    fn-type $ Fn reel.typed/Control $ -> Unit
                    , &unit
                respo.memo/with-memo-frame $ fn () $ comp-records
                  [] $ respo.schema/state-value $ []
                  , None ignore-control
              :tags $ #{} :js-only :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-nil-only-record-tuple)
              :code $ quote $ let
                  js-nil $ fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                  ignore-control $ fn (control)
                    fn-type $ Fn reel.typed/Control $ -> Unit
                    , &unit
                respo.memo/with-memo-frame $ fn () $ comp-records
                  [] $ respo.schema/state-value $ [] (js-nil)
                  , None ignore-control
              :tags $ #{} :js-only :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel record must be a List") (:name |rejects-non-list-record-item)
              :code $ quote $ let
                  ignore-control $ fn (control)
                    fn-type $ Fn reel.typed/Control $ -> Unit
                    , &unit
                respo.memo/with-memo-frame $ fn () $ comp-records
                  [] $ respo.schema/state-value 42
                  , None ignore-control
              :tags $ #{} :js-only :legacy-boundary :unit
        'control-handler $ %{} 'CodeEntry
          :doc "|Send a nominal Control to the callback. The app's Respo dispatch is not used, so it can keep accepting only the app's own Op."
          :code $ quote $ defn control-handler (control on-control)
            fn (event dispatch!)
              fn-type $ Fn respo.schema/RespoEvent
                Fn *dispatch-op (-> Unit) (:features :io :state)
                -> Unit
                :features :io :state
              on-control control
          :schema $ quote $ Fn reel.typed/Control
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
        'css-record $ %{} 'CodeEntry
          :code $ quote $ defstyle css-record
            {}
              |$0 $ {} (:cursor :pointer) (:padding "|0 4px") (:white-space :nowrap) (:cursor :pointer) (:overflow :hidden) (:text-overflow :ellipsis)
              |$0:hover $ {} $ :background-color |#eee
          :schema $ quote String
        'css-records $ %{} 'CodeEntry
          :code $ quote $ defstyle css-records
            {} $ |& $ {} (:overflow :auto) (:flex-shrink 0) (:padding-bottom 120) (:padding-top 16) (:width 320) (:font-size 12)
          :schema $ quote String
        'enum-params $ %{} 'CodeEntry
          :code $ quote $ defn enum-params (action)
            if (enum? action)
              match
                js-value:as-object $ js-value:from action
                (:some obj)
                  match (try-js-cast obj EnumTupleHost)
                    (:some host) host.:fields
                    (:none)
                      assert-type ([]) (List respo.schema/StateValue)
                (:none)
                  assert-type ([]) (List respo.schema/StateValue)
              assert-type ([]) (List respo.schema/StateValue)
          :schema $ quote $ Fn T
            -> $ List respo.schema/StateValue
            :generics T
            :features :erased-cache :js-ffi
            :open :reflect
        'literal? $ %{} 'CodeEntry
          :code $ quote $ defn literal? (x)
            or
              .ok? $ try-decode-map-as x Tag
              .ok? $ try-decode-map-as x Number
              .ok? $ try-decode-map-as x String
              .ok? $ try-decode-map-as x Symbol
              .ok? $ try-decode-map-as x Bool
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:features :js-ffi)
        'on-recall $ %{} 'CodeEntry
          :code $ quote $ defn on-recall (idx on-control)
            reel.comp.records/control-handler (reel.typed/Control :recall idx) on-control
          :schema $ quote $ Fn Number
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> $ Fn respo.schema/RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            :features :js-ffi
        'render-action-item $ %{} 'CodeEntry
          :code $ quote $ defn render-action-item (idx item)
            respo.core/keyed-element idx $ if (shallow-data? item)
              <> (to-lispy-string item) style-action-sep
              div
                {} (:class-name style-type-tag)
                  :style $ {} $ :display :inline-block
                  :on-click $ fn (e d!) (tab-echo! item)
                <> $ match (respo.schema/state-value item)
                  (Map _) |:map
                  (List _) |:list
                  (Set _) |:set
                  _ $ cond
                      .some? $ try-struct->map item
                      , |:struct
                    (enum? item) |:enum
                    (fn? item) |:fn
                    (ref? item) |:ref
                    true |:data
          :schema $ quote $ Fn Number T (-> respo.schema/ChildPair) (:generics T) (:open :decode)
        'shallow-data? $ %{} 'CodeEntry
          :code $ quote $ defn shallow-data? (item)
            match (respo.schema/state-value item)
              (Bool _) true
              (Number _) true
              (String _) true
              (Tag _) true
              (Symbol _) true
              (List xs) (every? xs literal?)
              (Map m)
                every? m $ fn (entry)
                  let[] (k v) entry $ and (literal? k) (literal? v)
              _ false
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:features :erased-cache :js-ffi) (:open :reflect)
        'style-action-sep $ %{} 'CodeEntry
          :code $ quote $ defstyle style-action-sep
            {} $ |& $ {} (:margin "|0 4px")
          :schema $ quote String
        'style-data $ %{} 'CodeEntry
          :code $ quote $ def style-data
            {} (:max-width 100) (:overflow :hidden) (:text-overflow :ellipsis) (:white-space :nowrap) (:display :inline-block) (:vertical-align :middle)
          :schema $ quote $ Map Tag StyleDataValue
        'style-type-tag $ %{} 'CodeEntry
          :code $ quote $ defstyle style-type-tag
            {}
              |& $ {}
                :border $ str "|1px solid " $ hsl 0 0 80
                :border-radius |4px
                :padding "|0 8px"
                :line-height |1.4
                :cursor :pointer
                :margin "|0 4px"
              |&:hover $ {} $ :box-shadow
                str "|0px 0px 2px 2px " $ hsl 0 0 0 0.06
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.comp.records $ :require
          respo.core :refer $ defcomp <> div span style list-> memo-comp-by
          respo.css :refer $ defstyle
          reel.style :as css
          respo.comp.space :refer $ space-x
          reel.style :as reel-style
          respo.util.format :refer $ hsl
          reel.util :refer $ tab-echo!
    'reel.comp.reel $ %{} 'FileEntry
      :defs $ {}
        'comp-controlled-reel $ %{} 'CodeEntry
          :doc "|Render typed Reel devtools and deliver Control through a separate callback from app dispatch."
          :code $ quote $ defcomp comp-controlled-reel (reel user-styles on-control)
            comp-reel ({}) (typed-compat/view-data reel) user-styles on-control
          :schema $ quote $ Fn (reel.typed/State Op Store) (Map respo.schema/StyleKey respo.schema/CssEntryValue)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :generics Op Store
            :features :state
        'comp-operations $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-operations (stopped? on-control)
            div
              {} $ :style $ {}
                :border-bottom $ str "|1px solid " $ hsl 0 0 90
                :padding "|0 4px"
              render-button |Merge
                reel.comp.records/control-handler (reel.typed/Control :merge) on-control
                , true
              render-button |Reset
                reel.comp.records/control-handler (reel.typed/Control :reset) on-control
                , true
              render-button |Step
                reel.comp.records/control-handler (reel.typed/Control :step) on-control
                , stopped?
              render-button |Run
                reel.comp.records/control-handler (reel.typed/Control :run) on-control
                , stopped?
              render-button |Close
                reel.comp.records/control-handler (reel.typed/Control :toggle) on-control
                not stopped?
          :schema $ quote $ Fn Bool
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
        'comp-reel $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-reel (states reel user-styles on-control)
            if
              reel.schema/legacy-truthy? $ reel.schema/field-or reel :display? false
              div
                {}
                  :class-name $ str-spaced css/flex css/column css-reel
                  :style user-styles
                memo-comp-by :operations comp-operations
                  reel.schema/legacy-truthy? $ reel.schema/field-or reel :stopped? false
                  , on-control
                div
                  {} $ :class-name $ str-spaced css/expand css/row
                  comp-records (reel.schema/records-of reel) (reel.schema/pointer-of reel) on-control
                  div
                    {}
                      :class-name $ str-spaced css/column css/expand
                      :style $ {} (:overflow :auto) (:padding "|0 8px")
                        :border-left $ str "|1px solid " $ hsl 0 0 94
                    let
                        records $ reel.schema/records-of reel
                        pointer $ reel.schema/pointer-of reel
                        record $ if
                          reel.schema/legacy-truthy? $ reel.schema/field-or reel :stopped? false
                          &let
                            stopped-pointer $ reel.util/unwrap-option pointer
                            if (> stopped-pointer 0)
                              get records $ dec stopped-pointer
                              , None
                          last records
                      if (.some? record)
                        let[] (action op-id op-time)
                          decode-map-as (reel.util/unwrap-option record) 'List
                          div
                            {}
                              :class-name $ str-spaced css/font-code css/column
                              :style $ {} $ :font-size 12
                            div
                              {} (:class-name css/row-parted)
                                :style $ {} $ :border-bottom
                                  str "|1px solid " $ hsl 0 0 94
                              div ({})
                                <> $ str op-time
                                space-x 8
                                <> $ str op-id
                              match pointer
                                (:some idx)
                                  if (not= idx 0)
                                    Some $ span $ {} (:inner-text |Remove) (:class-name css/font-fancy)
                                      :style $ {} (:cursor :pointer) (:font-size 12)
                                        :color $ hsl 20 100 70
                                      :on-click $ reel.comp.records/control-handler (reel.typed/Control :remove idx) on-control
                                    , None
                                (:none) None
                            div
                              {} (:class-name css/expand)
                                :style $ {} (:padding "|8px 0") (:white-space :pre)
                              ; <> $ trim $ format-cirru-edn action
                              comp-action action
                        <> |nil
                    div
                      {} $ :class-name $ str-spaced css/expand css/font-code css-snippet
                      <> $ trim $ format-cirru-edn (reel.schema/require-field reel :store)
              span $ {}
          :schema $ quote $ Fn respo.schema/States ReelInput (Map respo.schema/StyleKey respo.schema/CssEntryValue)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :generics ReelInput
            :features :state
            :open :decode
        'comp-typed-reel $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-typed-reel (states reel user-styles on-control)
            assert-type
              comp-reel states (typed-compat/view-data reel) user-styles on-control
              , respo.schema/Component
          :schema $ quote $ Fn respo.schema/States (reel.typed/State Op Store) (Map respo.schema/StyleKey respo.schema/CssEntryValue)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :generics Op Store
            :features :state
        'css-reel $ %{} 'CodeEntry
          :code $ quote $ defstyle css-reel
            {} $ |$0 $ {} (:width |60%) (:height |80%) (:right |0px) (:bottom |0px) (:position :fixed)
              :background-color $ hsl 0 0 100 0.7
              :border $ str "|1px solid " $ hsl 0 0 90
              :font-size 14
              :backdrop-filter "|blur(2px)"
              :z-index 9999
              :border-radius |6px
          :schema $ quote String
        'css-snippet $ %{} 'CodeEntry
          :code $ quote $ defstyle css-snippet
            {} $ |$0 $ {} (:font-size 12) (:white-space :pre) (:padding "|16px 0px 200px 0px") (:line-height |20px) (:overflow :auto)
              :border-top $ str "|1px solid " $ hsl 0 0 94
          :schema $ quote String
        'render-button $ %{} 'CodeEntry
          :code $ quote $ defn render-button (guide on-click enabled?)
            div
              respo.schema/DomProps :class-name (Some css/link) :style
                Some $ if enabled?
                  assert-type
                    {} $ :user-select :none
                    Map respo.schema/StyleKey respo.schema/CssEntryValue
                  assert-type
                    {} (:user-select :none)
                      :color $ hsl 0 0 90
                    Map respo.schema/StyleKey respo.schema/CssEntryValue
                , :on-click $ Some $ if enabled? on-click
                  fn (e d!) &unit
              <> guide
          :schema $ quote $ Fn String
            Fn respo.schema/RespoEvent
              Fn *dispatch-op (-> Unit) (:features :io :state)
              -> Unit
              :features :io :state
            , Bool (-> respo.schema/Element) (:features :js-ffi)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.comp.reel $ :require
          respo.core :refer $ defcomp <> >> div button span list-> memo-comp-by
          respo.css :refer $ defstyle
          respo.util.format :refer $ hsl
          respo.comp.inspect :refer $ comp-inspect
          reel.style :as css
          respo.comp.space :refer $ space-x
          reel.comp.records :refer $ comp-records
          respo-value.comp.value :refer $ comp-value
          reel.style :as style
          reel.comp.records :refer $ comp-action
          reel.typed-compat :as typed-compat
    'reel.core $ %{} 'FileEntry
      :defs $ {}
        'LegacyRefresh $ %{} 'CodeEntry
          :doc "|Internal fixture struct for legacy refresh-reel nominal-root test."
          :code $ quote $ defstruct LegacyRefresh (:base String) (:store String)
            :records $ List Number
            :merged? Bool
            :stopped? Bool
          :schema $ quote StructDef
          :tags $ #{} :internal
        'as-legacy-updater $ %{} 'CodeEntry
          :code $ quote $ defn as-legacy-updater (updater)
            unsafe-coerce updater $ Fn respo.schema/StateValue respo.schema/StateValue respo.schema/StateValue respo.schema/StateValue (-> respo.schema/StateValue) (:features :state)
          :schema $ quote $ Fn Updater
            -> $ Fn respo.schema/StateValue respo.schema/StateValue respo.schema/StateValue respo.schema/StateValue (-> respo.schema/StateValue) (:features :state)
            :generics Updater
            :features :erased-cache :js-ffi
            :open :decode
        'play-records $ %{} 'CodeEntry
          :code $ quote $ defn play-records (store records updater pointer)
            let
                ptr $ match (try-decode-map-as pointer Number)
                  (:ok n) n
                  (:err _) (raise "|play-records expected a Number pointer")
              if (&= 0 ptr) (respo.schema/state-value store)
                let
                    record-list $ reel.schema/checked-records records
                    apply-fn $ as-legacy-updater updater
                  play-records-loop (respo.schema/state-value store) record-list apply-fn ptr
          :schema $ quote $ Fn Store Records Updater Pointer (-> respo.schema/StateValue) (:generics Store Records Updater Pointer) (:features :erased-cache :js-ffi :state) (:open :decode)
          :tests $ []
            %{} 'TestEntry
              :name |zero-pointer-does-not-consume-records-or-call-updater
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                assert= |base $ play-records |base
                  (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                  , updater 0
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry
              :name |legacy-tuples-replay-in-order-and-do-not-mutate-input
              :code $ quote $ let
                  records $ [] ([] 5 |a 10) ([] 7 |b 20)
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    str store |/ op |: id |@ time
                assert= |base/5:a@10/7:b@20 $ play-records |base records updater 2
                assert=
                  [] ([] 5 |a 10) ([] 7 |b 20)
                  , records
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-nil-record-container)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base
                  (fn () (fn-type (Fn (-> (JsNullish Number)) (:features :js-ffi))) nil)
                  , updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel record must be a List") (:name |rejects-non-list-record-entry)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base ([] 42) updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-empty-record-list)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base ([]) updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel record must be a List") (:name |rejects-nil-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base
                  [] $
                    fn ()
                      fn-type $ Fn
                        -> $ JsNullish Number
                        :features :js-ffi
                      , nil
                  , updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel record must be a List") (:name |rejects-false-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base ([] false) updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel record must be a List") (:name |rejects-zero-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base ([] 0) updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel record must be a List") (:name |rejects-empty-string-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base ([] |) updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-empty-tuple-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base
                  [] $ []
                  , updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-one-item-tuple-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base
                  [] $ [] :op
                  , updater 1
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-two-item-tuple-record-item)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                play-records |base
                  [] $ [] :op |id
                  , updater 1
              :tags $ #{} :legacy-boundary :unit
        'play-records-loop $ %{} 'CodeEntry
          :code $ quote $ defn play-records-loop (store record-list apply-fn ptr)
            if (&= 0 ptr) store $ let
                first-record $ .unwrap-or (first record-list)
                  respo.schema/state-value $ []
                record $ match first-record
                  (List xs) xs
                  _ $ raise "|Reel record must be a List"
              let[] (op op-id op-time) record $ &let
                next-store $ apply-fn store op op-id op-time
                recur next-store (rest record-list) apply-fn $ dec ptr
          :schema $ quote $ Fn respo.schema/StateValue (List respo.schema/StateValue)
            Fn respo.schema/StateValue respo.schema/StateValue respo.schema/StateValue respo.schema/StateValue (-> respo.schema/StateValue) (:features :state)
            , Number (-> respo.schema/StateValue) (:features :erased-cache :js-ffi :state)
        'reel-control-op? $ %{} 'CodeEntry
          :code $ quote $ defn reel-control-op? (op)
            if (enum? op)
              starts-with? (enum-tag-text op) |:reel/
              , false
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |classifies-reel-control-ops)
            :code $ quote $ do
              assert= true $ reel-control-op? $ reel.typed/LegacyControlInput :reel/toggle
              assert= false $ reel-control-op? $ reel.typed/LegacyControlInput :task/add
            :tags $ #{} :unit
        'reel-invalid-payload-op? $ %{} 'CodeEntry
          :code $ quote $ defn reel-invalid-payload-op? (op)
            if (enum? op)
              let
                  tag $ enum-tag-text op
                or (&= tag |:reel/remove) (&= tag |:reel/recall)
              , false
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :reflect)
        'reel-updater $ %{} 'CodeEntry
          :code $ quote $ defn reel-updater (updater reel op)
            ; println |Name: $ turn-string op
            let
                reel-map $ match (respo.schema/state-value reel)
                  (Map m)
                    foldl m
                      assert-type ({}) (Map Tag respo.schema/StateValue)
                      fn (acc entry)
                        let[] (k v) entry $ match k
                          (Tag t) (&map:assoc acc t v)
                          _ acc
                  _ $ raise $ str "|[reel] expected reel map, got: " (to-lispy-string reel)
                apply-fn $ as-legacy-updater updater
                empty-delta $ assert-type ({}) (Map Tag respo.schema/StateValue)
                op-id $ generate-id!
                op-time $ host/now-ms
              if (reel-control-op? op)
                let
                    changes $ let
                        pointer $ reel.schema/pointer-of reel-map
                        records $ reel.schema/records-of reel-map
                        stopped? $ reel.schema/legacy-truthy? $ reel.schema/field-or reel-map :stopped? false
                      match (reel.typed/decode-control op)
                        (:some ctrl)
                          match ctrl
                            (:toggle)
                              Some $ &map:assoc empty-delta :display? $ respo.schema/state-value
                                not $ reel.schema/legacy-truthy? $ reel.schema/field-or reel-map :display? false
                            (:recall idx)
                              let
                                  new-store $ play-records (reel.schema/require-field reel-map :base) records updater idx
                                Some $ -> empty-delta
                                  &map:assoc :pointer $ respo.schema/state-value $ Some idx
                                  &map:assoc :stopped? $ respo.schema/state-value true
                                  &map:assoc :store new-store
                            (:run)
                              let
                                  new-store $ play-records (reel.schema/require-field reel-map :base) records updater $ count records
                                Some $ -> empty-delta (&map:assoc :store new-store)
                                  &map:assoc :stopped? $ respo.schema/state-value false
                                  &map:assoc :pointer $ respo.schema/state-value None
                            (:step)
                              if stopped?
                                if
                                  < (count records) 2
                                  , None $ &let
                                    step-pointer $ reel.util/unwrap-option pointer
                                    if
                                      < step-pointer $ count records
                                      let
                                          next-pointer $ inc step-pointer
                                          next-record $ &list:nth records step-pointer
                                          next-list $ match next-record
                                            (List xs) xs
                                            _ $ raise "|Reel record must be a List"
                                        let[] (old-op old-id old-time) next-list $ Some $ -> empty-delta
                                          &map:assoc :pointer $ respo.schema/state-value $ Some next-pointer
                                          &map:assoc :store $ apply-fn (reel.schema/require-field reel-map :store) old-op old-id old-time
                                      Some $ -> empty-delta
                                        &map:assoc :store $ reel.schema/require-field reel-map :base
                                        &map:assoc :pointer $ respo.schema/state-value $ Some 0
                                , None
                            (:merge)
                              Some $ if stopped?
                                if
                                  = (Some 0) pointer
                                  , empty-delta $ let
                                      merge-pointer $ reel.util/unwrap-option pointer
                                      new-store $ play-records (reel.schema/require-field reel-map :base) records updater merge-pointer
                                    -> empty-delta (&map:assoc :store new-store) (&map:assoc :base new-store)
                                      &map:assoc :pointer $ respo.schema/state-value $ Some 0
                                      &map:assoc :records $ respo.schema/state-value $ slice-records-from records merge-pointer
                                      &map:assoc :merged? $ respo.schema/state-value true
                                -> empty-delta
                                  &map:assoc :base $ reel.schema/require-field reel-map :store
                                  &map:assoc :pointer $ respo.schema/state-value None
                                  &map:assoc :records $ respo.schema/state-value $ []
                                  &map:assoc :merged? $ respo.schema/state-value true
                            (:reset)
                              Some $ if stopped?
                                &map:assoc empty-delta :records $ respo.schema/state-value $ slice-records-until records (reel.util/unwrap-option pointer)
                                -> empty-delta
                                  &map:assoc :store $ reel.schema/require-field reel-map :base
                                  &map:assoc :pointer $ respo.schema/state-value None
                                  &map:assoc :records $ respo.schema/state-value $ []
                                  &map:assoc :stopped? $ respo.schema/state-value false
                            (:remove idx)
                              if (&= 0 idx) None $ Some $ -> reel-map
                                &map:assoc :pointer $ respo.schema/state-value $ .map pointer dec
                                &map:assoc :records $ respo.schema/state-value $ remove-record-at records idx
                                &map:assoc :store $ play-records (reel.schema/require-field reel-map :base) records updater $ dec idx
                        (:none)
                          if (reel-invalid-payload-op? op)
                            raise $ str "|[reel] invalid control payload: " op
                            do
                              host/console-warn! $ str "|Unknown reel/ op:" op
                              , None
                  match changes
                    (:none) reel-map
                    (:some delta) (merge reel-map delta)
                let
                    data-pack $ respo.schema/state-value $ [] (respo.schema/state-value op) (respo.schema/state-value op-id) (respo.schema/state-value op-time)
                  if
                    reel.schema/legacy-truthy? $ reel.schema/field-or reel-map :stopped? false
                    &map:assoc reel-map :records $ respo.schema/state-value $ conj (reel.schema/records-of reel-map) data-pack
                    -> reel-map
                      &map:assoc :store $ apply-fn (reel.schema/require-field reel-map :store) (respo.schema/state-value op) (respo.schema/state-value op-id) (respo.schema/state-value op-time)
                      &map:assoc :records $ respo.schema/state-value $ conj (reel.schema/records-of reel-map) data-pack
          :schema $ quote $ Fn Updater Reel Op
            -> $ Map Tag respo.schema/StateValue
            :generics Updater Reel Op
            :features :erased-cache :js-ffi :state
            :open :decode
          :tests $ []
            %{} 'TestEntry
              :name |legacy-control-reads-keep-optional-fields-and-eager-validation
              :code $ quote $ let
                  calls $ ref 0
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode) (:features :state)
                    reset! calls $ inc @calls
                    , store
                  js-nil $ fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                  absent $ {}
                    :records $ []
                    :display? false
                  explicit-nil $ {}
                    :records $ []
                    :pointer $ js-nil
                    :base $ js-nil
                    :display? false
                assert= (.assoc absent :display? true)
                  reel-updater updater absent $ reel.typed/LegacyControlInput :reel/toggle
                assert= (.assoc explicit-nil :display? true)
                  reel-updater updater explicit-nil $ reel.typed/LegacyControlInput :reel/toggle
                assert= 0 @calls
              :tags $ #{} :js-only :unit
            %{} 'TestEntry
              :name |legacy-business-map-writes-keep-callback-and-records
              :code $ quote $ let
                  calls $ ref 0
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode) (:features :state)
                    reset! calls $ inc @calls
                    str
                      decode-map-as store $ quote String
                      decode-map-as op $ quote Number
                  source $ {} (:base |base) (:store |base) (:stopped? false) (:extra |keep)
                    :records $ []
                  updated $ reel-updater updater source 5
                  records $ reel.schema/records-of updated
                  record $ decode-map-as
                    .unwrap $ first records
                    quote List
                  stopped $ .assoc source :stopped? true
                  stopped-updated $ reel-updater updater stopped 7
                assert= 1 @calls
                assert= |base5 $ reel.schema/require-field updated :store
                assert= |keep $ reel.schema/require-field updated :extra
                assert= 1 $ count records
                assert= 3 $ count record
                assert= 5 $ .unwrap $ first record
                assert= true $ .ok? $ try-decode-map-as
                  .unwrap $ nth record 1
                  quote String
                assert= true $ .ok? $ try-decode-map-as
                  .unwrap $ nth record 2
                  quote Number
                assert= |base $ reel.schema/require-field source :store
                assert= ([]) (reel.schema/require-field source :records)
                assert= |base $ reel.schema/require-field stopped-updated :store
                assert= 1 $ count $ reel.schema/records-of stopped-updated
              :tags $ #{} :js-only :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap true) (:name |rejects-control-without-records)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                reel-updater updater
                  {} $ :display? false
                  reel.typed/LegacyControlInput :reel/toggle
              :tags $ #{} :js-only :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-control-with-non-list-records)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |Unexpected-updater-call
                reel-updater updater
                  {} $ :records false
                  reel.typed/LegacyControlInput :reel/toggle
              :tags $ #{} :js-only :unit
            %{} 'TestEntry (:expect-trap |callback-failure) (:name |propagates-updater-callback-failure)
              :code $ quote $ let
                  source $ {} (:base |base) (:store |base) (:stopped? false) (:extra |keep)
                    :records $ []
                  updater $ fn (store op id time)
                    fn-type $ Fn Dynamic Dynamic Dynamic Dynamic (-> Dynamic) (:open :decode)
                    raise |callback-failure
                reel-updater updater source 5
              :tags $ #{} :js-only :legacy-boundary :unit
        'refresh-reel $ %{} 'CodeEntry
          :code $ quote $ defn refresh-reel (reel base updater)
            let
                next-base $ if
                  reel.schema/legacy-truthy? $ reel.schema/field-or reel :merged? false
                  reel.schema/require-field reel :base
                  respo.schema/state-value base
                records $ reel.schema/records-of reel
                next-store $ respo.schema/state-value $ play-records next-base records updater
                  if
                    reel.schema/legacy-truthy? $ reel.schema/field-or reel :stopped? false
                    reel.util/unwrap-option $ reel.schema/pointer-of reel
                    count records
              match (respo.schema/state-value reel)
                (Map m)
                  respo.schema/state-value $ -> m
                    &map:assoc (respo.schema/state-value :base) next-base
                    &map:assoc (respo.schema/state-value :store) next-store
                _ $ match (try-struct-assoc reel :base next-base)
                  (:ok with-base)
                    match (try-struct-assoc with-base :store next-store)
                      (:ok updated) (respo.schema/state-value updated)
                      (:err msg) (raise msg)
                  (:err msg) (raise msg)
          :schema $ quote $ Fn Reel Base Updater (-> respo.schema/StateValue) (:generics Reel Base Updater) (:features :erased-cache :js-ffi :state) (:open :decode)
          :tests $ []
            %{} 'TestEntry (:name |legacy-refresh-checks-record-container)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn String Number String Number $ -> String
                    str store op
                assert= |next $ reel.schema/require-field
                  refresh-reel
                    {} (:base |base) (:store |base)
                      :records $ []
                      :merged? false
                      :stopped? false
                      :pointer $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                    , |next updater
                  , :store
                assert= |next5 $ reel.schema/require-field
                  refresh-reel
                    {} (:base |base) (:store |base)
                      :records $ [] $ [] 5 |id 10
                      :merged? false
                      :stopped? false
                      :pointer $
                        fn ()
                          fn-type $ Fn
                            -> $ JsNullish Number
                            :features :js-ffi
                          , nil
                    , |next updater
                  , :store
              :tags $ #{} :unit
            %{} 'TestEntry
              :name |legacy-refresh-preserves-mixed-map-and-nominal-root
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn String Number String Number $ -> String
                    str store op
                  source $ {} (|extra 1) (42 false)
                    :records $ []
                    :merged? false
                    :stopped? false
                  refreshed $ refresh-reel source |next updater
                  refreshed-map $ decode-map-as refreshed 'Map
                  nominal $ LegacyRefresh :base |base :store |base :records ([]) :merged? false :stopped? false
                  refreshed-nominal $ refresh-reel nominal |next updater
                assert= (Some 1) (get refreshed-map |extra)
                assert= (Some false) (get refreshed-map 42)
                assert= |next $ reel.schema/require-field refreshed :base
                assert= |next $ reel.schema/require-field refreshed :store
                assert= None $ get source :base
                assert= None $ get source :store
                assert=
                  LegacyRefresh :base |next :store |next :records ([]) :merged? false :stopped? false
                  , refreshed-nominal
                assert= |next $ reel.schema/require-field refreshed-nominal :base
                assert= |next $ reel.schema/require-field refreshed-nominal :store
                assert= |base $ reel.schema/require-field nominal :base
                assert= |base $ reel.schema/require-field nominal :store
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-nil-record-container)
              :code $ quote $ let
                  updater $ fn (store op id time)
                    fn-type $ Fn String Number String Number $ -> String
                    str store op
                refresh-reel
                  {} (:base |base) (:store |base)
                    :records $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    :merged? false
                    :stopped? false
                    :pointer $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                  , |next updater
              :tags $ #{} :unit
        'remove-record-at $ %{} 'CodeEntry
          :code $ quote $ defn remove-record-at (records idx)
            concat
              slice-records-until records $ dec idx
              slice-records-from records idx
          :schema $ quote $ Fn (List T) Number
            -> $ List T
            :generics T
        'slice-records-from $ %{} 'CodeEntry
          :code $ quote $ defn slice-records-from (records start)
            &list:slice records start $ count records
          :schema $ quote $ Fn (List T) Number
            -> $ List T
            :generics T
        'slice-records-until $ %{} 'CodeEntry
          :code $ quote $ defn slice-records-until (records end) (&list:slice records 0 end)
          :schema $ quote $ Fn (List T) Number
            -> $ List T
            :generics T
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.core $ :require (js-ffi.shared :as host)
          reel.util :refer $ enum-tag-text
    'reel.schema $ %{} 'FileEntry
      :defs $ {}
        'ReelField $ %{} 'CodeEntry
          :code $ quote $ defunion ReelField (List EdnValue) (Option Number) Bool
          :schema $ quote UnionDef
        'StoreField $ %{} 'CodeEntry
          :code $ quote $ defunion StoreField (List EdnValue) (Map Tag EdnValue)
          :schema $ quote UnionDef
        'checked-records $ %{} 'CodeEntry
          :code $ quote $ defn checked-records (value)
            match (respo.schema/state-value value)
              (List xs) xs
              _ $ raise "|Reel records must be a List"
          :schema $ quote $ Fn Input
            -> $ List respo.schema/StateValue
            :generics Input
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |checked-legacy-record-container)
              :code $ quote $ do
                assert= ([])
                  checked-records $ []
                assert=
                  [] $ [] :op |id 10
                  checked-records $ [] $ [] :op |id 10
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-nil-records)
              :code $ quote $ checked-records
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-number-records)
              :code $ quote $ checked-records 1
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-map-records)
              :code $ quote $ checked-records ({})
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|Reel records must be a List") (:name |rejects-none-records)
              :code $ quote $ checked-records None
              :tags $ #{} :unit
        'field-option $ %{} 'CodeEntry
          :doc "|Read a field of a legacy reel map, a record or a nominal struct as an Option: a missing key and a nil value are none, an Option value is used as it is, other values are present."
          :code $ quote $ defn field-option (value field)
            let
                found $ match (try-struct->map value)
                  (:some m) (get m field)
                  (:none)
                    match (respo.schema/state-value value)
                      (Map m)
                        get m $ respo.schema/state-value field
                      _ $ raise $ str "|[reel] expected map or struct, got: " (to-lispy-string value)
              match found
                (:some v) (unwrap-field-value v)
                (:none) None
          :schema $ quote $ Fn Input Tag
            -> $ Option respo.schema/StateValue
            :generics Input
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |legacy-map-keeps-mixed-key-boundary)
              :code $ quote $ let
                  source $ {} (:value "|中文🐈") (|extra 1) (42 false)
                assert= (Some "|中文🐈") (field-option source :value)
                assert= None $ field-option source :missing
                assert= 3 $ count source
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:name |nil-is-none-false-and-zero-are-present)
              :code $ quote $ let
                  source $ {}
                    :nil-value $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    :false-value false
                    :zero-value 0
                    :option-value $ Some 3
                    :none-value None
                assert= None $ field-option source :nil-value
                assert= (Some false) (field-option source :false-value)
                assert= (Some 0) (field-option source :zero-value)
                assert= (Some 3) (field-option source :option-value)
                assert= None $ field-option source :none-value
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry
              :name |nominal-record-fields-and-missing-key-remain-compatible
              :code $ quote $ let
                  record $ reel.typed/Record :op 42 :id "|记录🐈" :time 7
                assert= (Some 42) (field-option record :op)
                assert= (Some "|记录🐈") (field-option record :id)
                assert= (Some 7) (field-option record :time)
                assert= None $ field-option record :missing
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map or struct") (:name |rejects-nil-input)
              :code $ quote $ field-option
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                , :value
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map or struct") (:name |rejects-number-input)
              :code $ quote $ field-option 42 :value
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map or struct") (:name |rejects-string-input)
              :code $ quote $ field-option |text :value
              :tags $ #{} :legacy-boundary :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map or struct") (:name |rejects-list-input)
              :code $ quote $ field-option ([]) :value
              :tags $ #{} :legacy-boundary :unit
        'field-or $ %{} 'CodeEntry
          :doc "|Read a field, or default when field-option gives none."
          :code $ quote $ defn field-or (value field default)
            match (field-option value field)
              (:some v) v
              (:none) (respo.schema/state-value default)
          :schema $ quote $ Fn Input Tag Fallback (-> respo.schema/StateValue) (:generics Input Fallback) (:features :erased-cache :js-ffi) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |defaults-only-absent-fields)
            :code $ quote $ do
              assert= 1 $ field-or
                {} $ :a $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
                , :a 1
              assert= false $ field-or
                {} $ :a false
                , :a true
              assert= | $ field-or
                {} $ :a |
                , :a |x
            :tags $ #{} :unit
        'legacy-truthy? $ %{} 'CodeEntry
          :doc "|Legacy conditions treat nil, Unit and false as false; all other values remain true."
          :code $ quote $ defn legacy-truthy? (value)
            match (try-decode-map-as value Bool)
              (:ok b) b
              (:err _)
                not $ or (nil? value)
                  .ok? $ try-decode-map-as value Unit
          :schema $ quote $ Fn Value (-> Bool) (:generics Value) (:open :reflect)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-values)
            :code $ quote $ do
              assert= false $ legacy-truthy? $
                fn ()
                  fn-type $ Fn
                    -> $ JsNullish Number
                    :features :js-ffi
                  , nil
              assert= false $ legacy-truthy? &unit
              assert= false $ legacy-truthy? false
              assert= true $ legacy-truthy? true
              assert= true $ legacy-truthy? 0
              assert= true $ legacy-truthy? |
            :tags $ #{} :unit
        'pointer-of $ %{} 'CodeEntry
          :doc "|Pointer of a legacy reel map as an Option Number; a legacy number pointer counts as present."
          :code $ quote $ defn pointer-of (reel)
            match (field-option reel :pointer)
              (:some pointer)
                Some $ decode-map-as pointer 'Number
              (:none) None
          :schema $ quote $ Fn Input
            -> $ Option Number
            :generics Input
            :features :erased-cache :js-ffi
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |legacy-and-option-pointers)
            :code $ quote $ do
              assert= None $ pointer-of $ {}
                :pointer $
                  fn ()
                    fn-type $ Fn
                      -> $ JsNullish Number
                      :features :js-ffi
                    , nil
              assert= None $ pointer-of $ {} (:pointer None)
              assert= (Some 2)
                pointer-of $ {} $ :pointer 2
              assert= (Some 2)
                pointer-of $ {} $ :pointer (Some 2)
            :tags $ #{} :legacy-boundary :unit
        'records-of $ %{} 'CodeEntry
          :doc "|Records of a legacy reel map; a missing or non-list container raises."
          :code $ quote $ defn records-of (reel)
            match (field-option reel :records)
              (:some records) (checked-records records)
              (:none) (raise "|Reel records must be a List")
          :schema $ quote $ Fn Input
            -> $ List respo.schema/StateValue
            :generics Input
            :features :erased-cache :js-ffi
            :open :decode
        'reel $ %{} 'CodeEntry
          :code $ quote $ def reel
            {}
              :records $ []
              :pointer None
              :stopped? false
              :display? false
              :merged? false
          :schema $ quote $ Map Tag ReelField
        'require-field $ %{} 'CodeEntry
          :doc "|Read a field that must be present; raises with the field name when field-option gives none."
          :code $ quote $ defn require-field (value field)
            match (field-option value field)
              (:some v) v
              (:none)
                raise $ str "|[reel] missing field " field
          :schema $ quote $ Fn Input Tag (-> respo.schema/StateValue) (:generics Input) (:features :erased-cache :js-ffi) (:open :decode)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            {}
              :states $ {}
              :tasks $ []
          :schema $ quote $ Map Tag StoreField
        'unwrap-field-value $ %{} 'CodeEntry
          :code $ quote $ defn unwrap-field-value (v)
            cond
                nil? v
                , None
              (if (enum? v) (&= (&enum:definition v) (Some Option)) false)
                match
                  first $ &enum:params v
                  (:some inner)
                    Some $ respo.schema/state-value inner
                  (:none) None
              true $ Some $ respo.schema/state-value v
          :schema $ quote $ Fn V
            -> $ Option respo.schema/StateValue
            :generics V
            :features :erased-cache :js-ffi
            :open :decode
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.schema
    'reel.style $ %{} 'FileEntry
      :defs $ {}
        'button $ %{} 'CodeEntry
          :code $ quote $ defstyle button
            {}
              |$0 $ {} (:height |32px) (:padding "|0 12px") (:font-size |14px) (:border "|1px solid hsl(0 0% 85%)") (:border-radius |4px) (:background-color |white) (:cursor |pointer) (:display |inline-block) (:line-height |30px)
              |$0:hover $ {} (:color "|var(--rui-color-primary, hsl(200 80% 50%))") (:border-color "|var(--rui-color-primary, hsl(200 80% 50%))")
          :schema $ quote String
        'column $ %{} 'CodeEntry
          :code $ quote $ defstyle column
            {} $ |$0 $ {} (:display |flex) (:align-items |stretch) (:flex-direction |column)
          :schema $ quote String
        'expand $ %{} 'CodeEntry
          :code $ quote $ defstyle expand
            {} $ |$0 $ {} (:flex |1) (:overflow |auto)
          :schema $ quote String
        'flex $ %{} 'CodeEntry
          :code $ quote $ defstyle flex
            {} $ |$0 $ {} (:flex |1)
          :schema $ quote String
        'font-code $ %{} 'CodeEntry
          :code $ quote $ defstyle font-code
            {} $ |$0 $ {}
              :font-family "|var(--rui-font-mono, 'Source Code Pro', Menlo, 'Ubuntu Mono', Consolas, monospace)"
          :schema $ quote String
        'font-fancy $ %{} 'CodeEntry
          :code $ quote $ defstyle font-fancy
            {} $ |$0 $ {}
              :font-family "|var(--rui-font-display, 'Josefin Sans', 'Helvetica Neue', Arial, sans-serif)"
          :schema $ quote String
        'fullscreen $ %{} 'CodeEntry
          :code $ quote $ defstyle fullscreen
            {} $ |$0 $ {} (:position |absolute) (:left 0) (:top 0) (:width |100%) (:height |100%) (:overflow |auto)
          :schema $ quote String
        'global $ %{} 'CodeEntry
          :code $ quote $ defstyle global
            {} $ |$0 $ {}
              :font-family "|var(--rui-font-sans, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif)"
              :line-height |1.6
              :font-size |14px
          :schema $ quote String
        'input $ %{} 'CodeEntry
          :code $ quote $ defstyle input
            {}
              |$0 $ {} (:height |32px) (:padding "|0 8px") (:font-size |14px) (:border "|1px solid hsl(0 0% 85%)") (:border-radius |4px) (:outline |none) (:min-width |120px)
              |$0:focus $ {} $ :border-color "|var(--rui-color-primary, hsl(200 80% 50%))"
          :schema $ quote String
        'link $ %{} 'CodeEntry
          :code $ quote $ defstyle link
            {}
              |$0 $ {} (:display |inline-block) (:margin |4px) (:color "|var(--rui-color-primary, hsl(200 80% 50%))") (:text-decoration |underline) (:text-underline-offset |2px) (:cursor |pointer) (:user-select |none)
              |$0:hover $ {} $ :color "|var(--rui-color-primary-hover, hsl(200 80% 40%))"
          :schema $ quote String
        'row $ %{} 'CodeEntry
          :code $ quote $ defstyle row
            {} $ |$0 $ {} (:display |flex) (:align-items |stretch) (:flex-direction |row)
          :schema $ quote String
        'row-middle $ %{} 'CodeEntry
          :code $ quote $ defstyle row-middle
            {} $ |$0 $ {} (:display |flex) (:align-items |center) (:justify-content |flex-start) (:flex-direction |row)
          :schema $ quote String
        'row-parted $ %{} 'CodeEntry
          :code $ quote $ defstyle row-parted
            {} $ |$0 $ {} (:display |flex) (:align-items |center) (:justify-content |space-between) (:flex-direction |row)
          :schema $ quote String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.style $ :require
          respo.css :refer $ defstyle
    'reel.test-typed $ %{} 'FileEntry
      :defs $ {}
        'js-test-roots! $ %{} 'CodeEntry
          :code $ quote $ defn js-test-roots! ()
            respo.render.html/make-string $ respo.core/div $ {}
            , reel.comp.reel/comp-typed-reel reel.core/reel-updater &unit
          :schema $ quote $ Fn (-> Unit) (:features :erased-cache :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                initial $ assert-type (typed/new-reel |base) (typed/State Number String)
                live $ typed/record-op updater initial 5 |one 10
                queued $ typed/record-op updater (typed/recall updater live 0) 7 |two 20
                running $ typed/resume updater queued
              assert= |base $ :store queued
              assert= |base57 $ :store running
              assert= false $ :stopped? running
              assert= true $
                :pointer running
                , .none?
              assert=
                [] (typed/new-record 5 |one 10) (typed/new-record 7 |two 20)
                :records running
              assert= |base5 $ typed/play-records updater |base (:records running) 1
              , &unit
          :schema $ quote $ Fn (-> Unit)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.test-typed $ :require (reel.typed :as typed)
    'reel.typed $ %{} 'FileEntry
      :defs $ {}
        'Control $ %{} 'CodeEntry
          :code $ quote $ defenum Control (:toggle) (:recall Number) (:run) (:step) (:merge) (:reset) (:remove Number)
          :schema $ quote EnumDef
        'LegacyBadControlInput $ %{} 'CodeEntry
          :code $ quote $ defenum LegacyBadControlInput (:reel/recall String) (:reel/remove String)
          :schema $ quote EnumDef
        'LegacyControlInput $ %{} 'CodeEntry
          :code $ quote $ defenum LegacyControlInput (:reel/toggle) (:reel/recall Number) (:reel/run) (:reel/step) (:reel/merge) (:reel/reset) (:reel/remove Number) (:task/add) (:app/update String) (:mixed Number String Bool)
          :schema $ quote EnumDef
        'Record $ %{} 'CodeEntry
          :code $ quote $ defstruct Record (:generics Op) (:op Op) (:id String) (:time Number)
          :schema $ quote StructDef
        'State $ %{} 'CodeEntry
          :code $ quote $ defstruct State (:generics Op Store) (:base Store) (:store Store)
            :records $ List $ reel.typed/Record Op
            :pointer $ Option Number
            :stopped? Bool
            :display? Bool
            :merged? Bool
          :schema $ quote StructDef
        'apply-control $ %{} 'CodeEntry
          :doc "|Apply a typed Reel `Control` action (`:toggle`, `:recall`, `:run`, `:step`, `:merge`, `:reset`, `:remove`). Requires a pure `updater` (`Fn Store Op String Number (-> Store)`) so replaying history is deterministic and never re-executes `:io` side effects."
          :code $ quote $ defn apply-control (updater reel control)
            match control
              (:toggle) (toggle-display reel)
              (:recall pointer)
                if
                  and (>= pointer 0)
                    <= pointer $ count $ :records reel
                    = pointer $ floor pointer
                  recall updater reel pointer
                  , reel
              (:run) (resume updater reel)
              (:step) (step updater reel)
              (:merge) (merge-reel updater reel)
              (:reset) (reset-reel reel)
              (:remove pointer)
                if
                  = (:pointer reel) (Some pointer)
                  remove-current updater reel
                  , reel
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            , Control
              -> $ State Op Store
              :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |dispatch-equivalence)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                live $ record-op updater
                  record-op updater
                    assert-type (new-reel |base) (State Number String)
                    , 5 |one 10
                  , 7 |two 20
                paused $ recall updater live 1
              do
                assert= (toggle-display live)
                  apply-control updater live $ Control :toggle
                assert= paused $ apply-control updater live $ Control :recall 1
                assert= (resume updater paused)
                  apply-control updater paused $ Control :run
                assert= (step updater paused)
                  apply-control updater paused $ Control :step
                assert= (merge-reel updater paused)
                  apply-control updater paused $ Control :merge
                assert= (reset-reel paused)
                  apply-control updater paused $ Control :reset
                assert= (remove-current updater paused)
                  apply-control updater paused $ Control :remove 1
                assert= paused $ apply-control updater paused $ Control :remove 2
        'bind-reel-states $ %{} 'CodeEntry
          :doc "|Read `:states` from `(:store reel)` (defaulting to an empty States map when absent) and bind a scoped `state-op` constructor via `respo.hooks/bind-states-op`."
          :code $ quote $ defn bind-reel-states (reel state-op)
            bind-states-op
              field-or (:store reel) :states $ {}
              , state-op
          :schema $ quote $ Fn (State Op Store)
            Fn (List respo.schema/CoordKey) S (-> *dispatch-op) (:features :state)
            -> respo.schema/States
            :generics Op Store S
            :features :erased-cache :js-ffi :state
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |bind-reel-states-roundtrip)
              :code $ quote $ do
                let
                    *reel-ref $ ref $ assert-type (new-reel reel.app.updater/initial-store)
                      State reel.app.updater/Op $ Map Tag reel.app.updater/DemoStoreField
                    reel-d! $ fn (op)
                      fn-type $ Fn reel.app.updater/Op (-> Unit) (:features :io :state)
                      reset! *reel-ref $ record-op reel.app.updater/updater @*reel-ref op |op-id 100
                      , &unit
                    state-op $ fn (cursor next-state)
                      fn-type $ Fn (List respo.schema/CoordKey) String $ -> reel.app.updater/Op
                      reel.app.updater/Op :states cursor next-state
                    states0 $ bind-reel-states @*reel-ref state-op
                    slot0 $ respo.hooks/use-state (respo.core/>> states0 :todolist) String |
                  assert= | $ .get slot0
                  assert= ([] :todolist) (.cursor slot0)
                  .set! slot0 "|hello reel🐈" reel-d!
                  let
                      states1 $ bind-reel-states @*reel-ref state-op
                      slot1 $ respo.hooks/use-state (respo.core/>> states1 :todolist) String |
                    assert= "|hello reel🐈" $ .get slot1
                    .update! slot1
                      fn (s)
                        fn-type $ Fn String $ -> String
                        str s |!
                      , reel-d!
                  let
                      states2 $ bind-reel-states @*reel-ref state-op
                      slot2 $ respo.hooks/use-state (respo.core/>> states2 :todolist) String |
                    assert= "|hello reel🐈!" $ .get slot2
                    .reset! slot2 reel-d!
                  let
                      states3 $ bind-reel-states @*reel-ref state-op
                      slot3 $ respo.hooks/use-state (respo.core/>> states3 :todolist) String |
                    assert= | $ .get slot3
                    assert= 3 $ count $ :records @*reel-ref
                let
                    storeless-reel $ assert-type
                      new-reel $ {} $ :tasks ([])
                      State reel.app.updater/Op $ Map Tag $ List String
                    states-empty $ bind-reel-states storeless-reel $ fn (cursor next-state)
                      fn-type $ Fn (List respo.schema/CoordKey) String $ -> reel.app.updater/Op
                      reel.app.updater/Op :states cursor next-state
                    branch $ respo.core/>> states-empty :todolist
                    slot-empty $ respo.hooks/use-state branch String |fallback
                  assert= |fallback $ .get slot-empty
                  assert=
                    reel.app.updater/Op :states ([] :todolist) |next
                    respo.hooks/build-states-op branch (.cursor slot-empty) |next
              :tags $ #{} :unit
            %{} 'TestEntry (:name |hook-sandbox-state-slot)
              :code $ quote $ let
                  sandbox $ respo.hooks/make-hook-sandbox
                  d! $ .dispatcher sandbox
                  slot0 $ respo.hooks/use-state
                    respo.core/>> (.states sandbox) :todolist
                    , String |
                assert= | $ .get slot0
                assert= ([] :todolist) (.cursor slot0)
                assert= 0 $ .dispatch-count sandbox
                .set! slot0 |draft-1 d!
                assert= 1 $ .dispatch-count sandbox
                let
                    slot1 $ respo.hooks/use-state
                      respo.core/>> (.states sandbox) :todolist
                      , String |
                  assert= |draft-1 $ .get slot1
                  .update! slot1
                    fn (s)
                      fn-type $ Fn String $ -> String
                      str s |!
                    , d!
                assert= 2 $ .dispatch-count sandbox
                let
                    slot2 $ respo.hooks/use-state
                      respo.core/>> (.states sandbox) :todolist
                      , String |
                  assert= |draft-1! $ .get slot2
                  .reset! slot2 d!
                assert= 3 $ .dispatch-count sandbox
                let
                    slot3 $ respo.hooks/use-state
                      respo.core/>> (.states sandbox) :todolist
                      , String |
                  assert= | $ .get slot3
              :tags $ #{} :native-only :unit
        'decode-control $ %{} 'CodeEntry
          :code $ quote $ defn decode-control (op)
            if (enum? op)
              let
                  tag $ &enum:nth op 0
                  arity $ &enum:count op
                  read-num $ fn ()
                    fn-type $ Fn $ -> (Option Number)
                    if (&= arity 2)
                      match
                        try-parse-cirru-list $ format-cirru-edn op
                        (:ok lines)
                          match (first lines)
                            (:some line)
                              match line
                                (List tokens)
                                  match (last tokens)
                                    (:some token)
                                      match token
                                        (String s)
                                          match
                                            edn:parse $ str "|do " s
                                            (:ok val)
                                              match val
                                                (:number n) (Some n)
                                                _ None
                                            (:err _) None
                                        _ None
                                    (:none) None
                                _ None
                            (:none) None
                        (:err _) None
                      , None
                cond
                    and (&= tag :reel/toggle) (&= arity 1)
                    Some $ Control :toggle
                  (and (&= tag :reel/run) (&= arity 1))
                    Some $ Control :run
                  (and (&= tag :reel/step) (&= arity 1))
                    Some $ Control :step
                  (and (&= tag :reel/merge) (&= arity 1))
                    Some $ Control :merge
                  (and (&= tag :reel/reset) (&= arity 1))
                    Some $ Control :reset
                  (&= tag :reel/recall)
                    match (read-num)
                      (:some n)
                        Some $ Control :recall n
                      (:none) None
                  (&= tag :reel/remove)
                    match (read-num)
                      (:some n)
                        Some $ Control :remove n
                      (:none) None
                  true None
              , None
          :schema $ quote $ Fn Input
            -> $ Option Control
            :generics Input
            :open :decode
          :tests $ [] $ %{} 'TestEntry (:name |control-decoding)
            :code $ quote $ do
              assert=
                Some $ Control :toggle
                decode-control $ LegacyControlInput :reel/toggle
              assert=
                Some $ Control :recall 2
                decode-control $ LegacyControlInput :reel/recall 2
              assert=
                Some $ Control :run
                decode-control $ LegacyControlInput :reel/run
              assert=
                Some $ Control :step
                decode-control $ LegacyControlInput :reel/step
              assert=
                Some $ Control :merge
                decode-control $ LegacyControlInput :reel/merge
              assert=
                Some $ Control :reset
                decode-control $ LegacyControlInput :reel/reset
              assert=
                Some $ Control :remove 1
                decode-control $ LegacyControlInput :reel/remove 1
              assert= None $ decode-control $ LegacyControlInput :app/update |text
              assert= None $ decode-control $ LegacyBadControlInput :reel/recall |bad
              assert= None $ decode-control $ LegacyBadControlInput :reel/remove |bad
            :tags $ #{} :unit
        'merge-reel $ %{} 'CodeEntry
          :code $ quote $ defn merge-reel (updater reel)
            if (:stopped? reel)
              let
                  pointer $ reel.util/unwrap-option $ :pointer reel
                if (&= pointer 0) reel $ let
                    base $ play-records updater (:base reel) (:records reel) pointer
                  struct-with reel (:base base) (:store base)
                    :records $ &list:slice (:records reel) pointer $ count (:records reel)
                    :pointer $ Some 0
                    :merged? true
              struct-with reel
                :base $ :store reel
                :records $ []
                :pointer None
                :merged? true
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            -> $ State Op Store
            :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |paused-and-live-merge)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                live $ record-op updater
                  record-op updater
                    assert-type (new-reel |base) (State Number String)
                    , 5 |one 10
                  , 7 |two 20
                paused $ recall updater live 1
                merged $ merge-reel updater paused
                merged-live $ merge-reel updater live
              do
                assert= |base5 $ :base merged
                assert= |base5 $ :store merged
                assert= (Some 0) (:pointer merged)
                assert=
                  [] $ new-record 7 |two 20
                  :records merged
                assert= |base57 $ :store $ resume updater merged
                assert= |base5 $ :store $ refresh updater merged |ignored
                assert= |base57 $ :base merged-live
                assert= 0 $ count $ :records merged-live
                assert= true $ :merged? merged-live
                let
                    zero $ recall updater live 0
                  assert= zero $ merge-reel updater zero
        'new-record $ %{} 'CodeEntry
          :code $ quote $ defn new-record (op id time) (Record :op op :id id :time time)
          :schema $ quote $ Fn Op String Number
            -> $ reel.typed/Record Op
            :generics Op
        'new-reel $ %{} 'CodeEntry
          :code $ quote $ defn new-reel (base)
            State :base base :store base :records ([]) :pointer None :stopped? false :display? false :merged? false
          :schema $ quote $ Fn Store
            -> $ State Op Store
            :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |empty-typed-state)
            :code $ quote $ let
                reel $ assert-type (new-reel |initial) (State Number String)
              do
                assert= |initial $ :base reel
                assert= |initial $ :store reel
                assert= 0 $ count $ :records reel
                assert= true $
                  :pointer reel
                  , .none?
                assert= false $ :stopped? reel
                assert= false $ :display? reel
                assert= false $ :merged? reel
        'play-records $ %{} 'CodeEntry
          :code $ quote $ defn play-records (updater base records limit)
            foldl (&list:slice records 0 limit) base $ fn (store record)
              fn-type $ Fn Store (reel.typed/Record Op) (-> Store)
              updater store (:op record) (:id record) (:time record)
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            , Store
              List $ reel.typed/Record Op
              , Number (-> Store) (:generics Op Store)
          :tests $ [] $ %{} 'TestEntry (:name |replay-prefix)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                records $ [] (new-record 5 |id-1 100) (new-record 7 |id-2 200)
              do
                assert= |base $ play-records updater |base records 0
                assert= |base5 $ play-records updater |base records 1
                assert= |base57 $ play-records updater |base records 2
        'recall $ %{} 'CodeEntry
          :code $ quote $ defn recall (updater reel pointer)
            assert "|Reel pointer must be an integer within the record range" $ and (>= pointer 0)
              <= pointer $ count $ :records reel
              = pointer $ floor pointer
            struct-with reel
              :store $ play-records updater (:base reel) (:records reel) pointer
              :pointer $ Some pointer
              :stopped? true
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            , Number
              -> $ State Op Store
              :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |recall-queue-resume)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                live $ record-op updater
                  assert-type (new-reel |base) (State Number String)
                  , 5 |one 10
                stopped $ recall updater live 0
                queued $ record-op updater stopped 7 |two 20
                running $ resume updater queued
              do
                assert= |base $ :store stopped
                assert= true $ :stopped? stopped
                assert= (Some 0) (:pointer stopped)
                assert= |base $ :store queued
                assert= 2 $ count $ :records queued
                assert= |base57 $ :store running
                assert= false $ :stopped? running
                assert= true $
                  :pointer running
                  , .none?
                assert= |base5 $ :store $ recall updater running 1
                assert= |base57 $ :store $ recall updater running 2
        'record-op $ %{} 'CodeEntry
          :doc "|Record a business operation into typed Reel state. The updater MUST be a pure function `Fn Store Op String Number (-> Store)` (no `:io` or `:state` features), because history controls (`recall`, `resume`, `step`, `merge-reel`, `refresh`) replay recorded operations; keep diagnostic logging and unknown-op validation at the `dispatch!` boundary before calling `record-op`."
          :code $ quote $ defn record-op (updater reel op op-id op-time)
            let
                record $ new-record op op-id op-time
                records $ append (:records reel) record
              if (:stopped? reel)
                struct-with reel $ :records records
                struct-with reel (:records records)
                  :store $ updater (:store reel) op op-id op-time
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            , Op String Number
              -> $ State Op Store
              :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |live-and-paused)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                initial $ assert-type (new-reel |base) (State Number String)
                live $ record-op updater initial 5 |id-1 100
                paused $ record-op updater
                  struct-with live $ :stopped? true
                  , 7 |id-2 200
              do
                assert= |base $ :base live
                assert= |base5 $ :store live
                assert= |base5 $ :store paused
                assert=
                  [] (new-record 5 |id-1 100) (new-record 7 |id-2 200)
                  :records paused
                assert= 0 $ count $ :records initial
        'refresh $ %{} 'CodeEntry
          :code $ quote $ defn refresh (updater reel base)
            let
                next-base $ if (:merged? reel) (:base reel) base
                limit $ if (:stopped? reel)
                  reel.util/unwrap-option $ :pointer reel
                  count $ :records reel
              struct-with reel (:base next-base)
                :store $ play-records updater next-base (:records reel) limit
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            , Store
              -> $ State Op Store
              :generics Op Store
        'remove-current $ %{} 'CodeEntry
          :code $ quote $ defn remove-current (updater reel)
            if (:stopped? reel)
              let
                  pointer $ reel.util/unwrap-option $ :pointer reel
                if (&= pointer 0) reel $ let
                    records $ &list:concat
                      &list:slice (:records reel) 0 $ dec pointer
                      &list:slice (:records reel) pointer $ count $ :records reel
                    next $ struct-with reel $ :records records
                  recall updater next $ dec pointer
              , reel
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            -> $ State Op Store
            :generics Op Store
        'reset-reel $ %{} 'CodeEntry
          :code $ quote $ defn reset-reel (reel)
            if (:stopped? reel)
              struct-with reel $ :records $ &list:slice (:records reel) 0
                reel.util/unwrap-option $ :pointer reel
              struct-with reel
                :store $ :base reel
                :records $ []
                :pointer None
                :stopped? false
          :schema $ quote $ Fn (State Op Store)
            -> $ State Op Store
            :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |reset-and-refresh)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                initial $ assert-type (new-reel |base) (State Number String)
                live $ record-op updater (record-op updater initial 5 |one 10) 7 |two 20
                paused $ recall updater live 1
                reset-paused $ reset-reel paused
                reset-live $ reset-reel live
              do
                assert= |base5 $ :store reset-paused
                assert= 1 $ count $ :records reset-paused
                assert= (Some 1) (:pointer reset-paused)
                assert= |base $ :store reset-live
                assert= 0 $ count $ :records reset-live
                assert= |next57 $ :store $ refresh updater live |next
                assert= |next5 $ :store $ refresh updater paused |next
                assert= |base57 $ :store $ refresh updater
                  struct-with live $ :merged? true
                  , |ignored
                assert= true $ :display? $ toggle-display initial
                assert= initial $ toggle-display $ toggle-display initial
        'resume $ %{} 'CodeEntry
          :code $ quote $ defn resume (updater reel)
            struct-with reel
              :store $ play-records updater (:base reel) (:records reel)
                count $ :records reel
              :pointer None
              :stopped? false
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            -> $ State Op Store
            :generics Op Store
        'step $ %{} 'CodeEntry
          :code $ quote $ defn step (updater reel)
            if
              and (:stopped? reel)
                >=
                  count $ :records reel
                  , 2
              let
                  pointer $ reel.util/unwrap-option $ :pointer reel
                if
                  < pointer $ count $ :records reel
                  struct-with reel
                    :pointer $ Some $ inc pointer
                    :store $ play-records updater (:store reel)
                      &list:slice (:records reel) pointer $ inc pointer
                      , 1
                  struct-with reel
                    :pointer $ Some 0
                    :store $ :base reel
              , reel
          :schema $ quote $ Fn
            Fn Store Op String Number $ -> Store
            State Op Store
            -> $ State Op Store
            :generics Op Store
          :tests $ [] $ %{} 'TestEntry (:name |stepping-and-removal)
            :code $ quote $ let
                updater $ fn (store op id time)
                  fn-type $ Fn String Number String Number $ -> String
                  str store op
                one $ record-op updater
                  assert-type (new-reel |base) (State Number String)
                  , 5 |one 10
                live $ record-op updater (record-op updater one 7 |two 20) 9 |three 30
                zero $ recall updater live 0
                step-one $ step updater zero
                step-two $ step updater step-one
                removed $ remove-current updater step-two
              do
                assert= live $ step updater live
                assert= |base5 $ :store step-one
                assert= |base57 $ :store step-two
                assert= |base $ :store $ step updater (step updater step-two)
                assert= |base5 $ :store removed
                assert= (Some 1) (:pointer removed)
                assert=
                  [] (new-record 5 |one 10) (new-record 9 |three 30)
                  :records removed
                assert= |base59 $ :store $ resume updater removed
                assert= live $ remove-current updater live
                assert= zero $ remove-current updater zero
                let
                    one-paused $ recall updater one 0
                  assert= one-paused $ step updater one-paused
        'toggle-display $ %{} 'CodeEntry
          :code $ quote $ defn toggle-display (reel)
            struct-with reel $ :display? $ not (:display? reel)
          :schema $ quote $ Fn (State Op Store)
            -> $ State Op Store
            :generics Op Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.typed $ :require
          respo.hooks :refer $ bind-states-op
          reel.schema :refer $ field-or
    'reel.typed-compat $ %{} 'FileEntry
      :defs $ {} $ 'view-data
        %{} 'CodeEntry
          :code $ quote $ defn view-data (reel)
            ->
              assert-type ({}) (Map Tag respo.schema/StateValue)
              &map:assoc :base $ respo.schema/state-value $ :base reel
              &map:assoc :store $ respo.schema/state-value $ :store reel
              &map:assoc :records $ respo.schema/state-value $ map (:records reel)
                fn (record)
                  fn-type $ Fn (typed/Record Op)
                    -> $ Tuple Op String Number
                  [] (:op record) (:id record) (:time record)
              &map:assoc :pointer $ respo.schema/state-value $ :pointer reel
              &map:assoc :stopped? $ respo.schema/state-value $ :stopped? reel
              &map:assoc :display? $ respo.schema/state-value $ :display? reel
              &map:assoc :merged? $ respo.schema/state-value $ :merged? reel
          :schema $ quote $ Fn (typed/State Op Store)
            -> $ Map Tag respo.schema/StateValue
            :generics Op Store
            :features :erased-cache :js-ffi
          :tests $ []
            %{} 'TestEntry (:name |legacy-view-shape)
              :code $ quote $ let
                  initial $ assert-type (typed/new-reel |base) (typed/State Number String)
                assert=
                  {} (:base |base) (:store |base)
                    :records $ []
                    :pointer None
                    :stopped? false
                    :display? false
                    :merged? false
                  view-data initial
            %{} 'TestEntry (:name |present-pointer-and-records-keep-legacy-shape)
              :code $ quote $ let
                  records $ [] (typed/Record :op 7 :id |first :time 10) (typed/Record :op 9 :id |second :time 20)
                  zero $ typed/State :base |base :store |current :records records :pointer (Some 0) :stopped? true :display? true :merged? false
                  later $ typed/State :base |base :store |current :records records :pointer (Some 2) :stopped? true :display? false :merged? true
                assert=
                  {} (:base |base) (:store |current)
                    :records $ [] ([] 7 |first 10) ([] 9 |second 20)
                    :pointer $ Some 0
                    :stopped? true
                    :display? true
                    :merged? false
                  view-data zero
                assert=
                  {} (:base |base) (:store |current)
                    :records $ [] ([] 7 |first 10) ([] 9 |second 20)
                    :pointer $ Some 2
                    :stopped? true
                    :display? false
                    :merged? true
                  view-data later
              :tags $ #{} :legacy-boundary :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.typed-compat $ :require (reel.typed :as typed)
    'reel.util $ %{} 'FileEntry
      :defs $ {}
        'BrowserStringHost $ %{} 'CodeEntry
          :code $ quote $ deftrait BrowserStringHost
            .toUpperCase $ Fn $ -> BrowserStringHost
            .charCodeAt $ Fn Number $ -> Number
          :ffi $ {} (:backend :js) (:kind :external-object) (:target :browser)
          :schema $ quote Trait
        'TabEcho $ %{} 'CodeEntry
          :code $ quote $ defenum TabEcho (:generics Data) (:tab-echo Data)
          :schema $ quote EnumDef
        'browser-window $ %{} 'CodeEntry
          :code $ quote $ defn browser-window () (browser/window-host)
          :schema $ quote $ Fn (-> browser/WindowHost) (:features :js-ffi)
        'enum-tag-text $ %{} 'CodeEntry
          :doc "|Extract the variant tag text (e.g. :reel/toggle) from an enum value without dynamic &enum:nth."
          :code $ quote $ defn enum-tag-text (value)
            match
              try-parse-cirru-list $ format-cirru-edn value
              (:ok lines)
                match (first lines)
                  (:some line)
                    match line
                      (List tokens)
                        match (get tokens 0)
                          (:some head-node)
                            match head-node
                              (String head)
                                let
                                    idx $ if (= head |%::) 2 1
                                  match (get tokens idx)
                                    (:some tag-node)
                                      match tag-node
                                        (String tag)
                                          if (starts-with? tag |')
                                            str |: $ slice tag 1
                                            , tag
                                        _ |
                                    (:none) |
                              _ |
                          (:none) |
                      _ |
                  (:none) |
              (:err _) |
          :schema $ quote $ Fn T (-> String) (:generics T)
        'keyboard-code $ %{} 'CodeEntry
          :code $ quote $ defn keyboard-code (keyboard)
            match
              .char-code-at
                js-string $ .to-upper-case $ js-string keyboard
                , 0
              (:some n) n
              (:none)
                decode-map-as js/Number.NaN $ quote Number
          :schema $ quote $ Fn String (-> Number) (:features :js-ffi)
        'listen-devtools! $ %{} 'CodeEntry
          :code $ quote $ defn listen-devtools! (keyboard on-control)
            listen-devtools-toggle! keyboard $ fn () $ on-control (reel.typed/Control :toggle)
          :schema $ quote $ Fn String
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
        'listen-devtools-toggle! $ %{} 'CodeEntry
          :code $ quote $ defn listen-devtools-toggle! (keyboard toggle!)
            browser/add-event-listener! |keydown $ fn (event)
              let
                  keyboard-event $ browser/keyboard-event-host event
                if
                  and (keyboard-event :shift-key?) (keyboard-event :meta-key?) (keyboard-event :alt-key?)
                    = (keyboard-code keyboard) (keyboard-event :key-code)
                  do (toggle!) &unit
                  , &unit
            , &unit
          :schema $ quote $ Fn String
            Fn (-> Unit) (:features :io :state)
            -> Unit
            :features :io :js-ffi :state
        'map-indexed-dynamic $ %{} 'CodeEntry
          :code $ quote $ defn map-indexed-dynamic (xs f) (map-indexed xs f)
          :schema $ quote $ Fn (List T)
            Fn Number T $ -> R
            -> $ List R
            :generics T R
          :tests $ []
            %{} 'TestEntry (:name |indexed-map-empty-and-populated)
              :code $ quote $ do
                assert= ([])
                  map-indexed-dynamic ([])
                    fn (i x)
                      fn-type $ Fn Number Number $ -> Number
                      + i x
                assert= ([] 10 21)
                  map-indexed-dynamic ([] 10 20)
                    fn (i x)
                      fn-type $ Fn Number Number $ -> Number
                      + i x
              :tags $ #{} :unit
            %{} 'TestEntry (:name |preserves-indexed-member-result-types)
              :code $ quote $ assert= ([] 1 3)
                map-indexed-dynamic ([] |a |abc)
                  fn (index text) (.len text)
              :tags $ #{} :unit
        'santinize-html-text $ %{} 'CodeEntry
          :code $ quote $ defn santinize-html-text (content)
            &str:replace
              &str:replace
                &str:replace (&str:replace content |& |&amp;) |< |&lt;
                , |> |&gt;
              , "| " |&nbsp;
          :schema $ quote $ Fn String (-> String)
        'tab-echo! $ %{} 'CodeEntry
          :doc "|Open the data in a new tab: :json or :edn as plain text, or by default in the EDN tree viewer. Moved from respo-ui.util so Reel no longer depends on respo-ui."
          :code $ quote $ defn tab-echo! (data format)
            match (format .unwrap-or :viewer)
              :json $ let
                  content $ js-ffi.contract/expect-string |JSON.stringify $ js/JSON.stringify (calcit.js/to-js-data data) js/undefined 2
                (browser/window-open |about:blank) .fold
                  fn () &unit
                  fn (window)
                    let
                        document window.:document
                      match (js-nullish->option document.:body)
                        (:some body)
                          browser/element-set-inner-html! body $ str |<pre> (santinize-html-text content) |</pre>
                        (:none) &unit
                    , &unit
              :edn $ let
                  content $ format-cirru-edn data
                (browser/window-open |about:blank) .fold
                  fn () &unit
                  fn (window)
                    let
                        document window.:document
                      match (js-nullish->option document.:body)
                        (:some body)
                          browser/element-set-inner-html! body $ str |<pre> (santinize-html-text content) |</pre>
                        (:none) &unit
                    , &unit
              _ $ let
                  content $ format-cirru-edn $ TabEcho :tab-echo data
                  app |https://r.tiye.me/Memkits/edn-tree-viewer/?mode=dev
                (browser/window-open app) .fold
                  fn () &unit
                  fn (window)
                    browser/set-timeout!
                      fn () $ window .post-message! content |https://r.tiye.me
                      , 20
                    browser/set-timeout!
                      fn () $ window .post-message! content |https://r.tiye.me
                      , 200
                    , &unit
            , &unit
          :schema $ quote $ Fn Data (Option Tag) (-> Unit) (:generics Data) (:features :js-ffi)
        'unwrap-option $ %{} 'CodeEntry
          :code $ quote $ defn unwrap-option (o)
            match o
              (:some v) v
              (:none) (raise "|unexpected none")
          :schema $ quote $ Fn (Option T) (-> T) (:generics T)
          :tests $ []
            %{} 'TestEntry (:name |preserves-option-payload)
              :code $ quote $ do
                assert= 8 $ + 1 $ unwrap-option (Some 7)
                assert= |value $ unwrap-option $ Some |value
              :tags $ #{} :unit
            %{} 'TestEntry (:expect-trap "|unexpected none") (:name |rejects-none)
              :code $ quote $ unwrap-option None
              :tags $ #{} :unit
        'update-map-dynamic $ %{} 'CodeEntry
          :doc "|Update key k of a map with f, which receives the current value as an Option (none when the key is missing)."
          :code $ quote $ defn update-map-dynamic (m k f)
            match (respo.schema/state-value m)
              (Map checked-map)
                let
                    key $ respo.schema/state-value k
                  &map:assoc checked-map key $ respo.schema/state-value $ f (get checked-map key)
              _ $ raise $ str "|[reel] expected map, got: " (to-lispy-string m)
          :schema $ quote $ Fn Input Key
            Fn (Option respo.schema/StateValue) (-> R) (:features :state)
            -> $ Map respo.schema/StateValue respo.schema/StateValue
            :generics Input Key R
            :features :erased-cache :js-ffi :state
            :open :decode
          :tests $ []
            %{} 'TestEntry (:name |absence-migration-map-update-boundary)
              :code $ quote $ let
                  calls $ ref 0
                  record $ fn (value-option)
                    fn-type $ Fn (Option Dynamic) (-> Dynamic) (:open :decode) (:features :state)
                    reset! calls $ inc @calls
                    match value-option
                      (:some value) value
                      (:none) :absent
                  source $ {}
                    :nil-value $
                      fn ()
                        fn-type $ Fn
                          -> $ JsNullish Number
                          :features :js-ffi
                        , nil
                    :false-value false
                    :zero-value 0
                    :empty-value |
                  absent $ update-map-dynamic source :missing record
                assert= :absent $ .unwrap $ get
                  decode-map-as absent $ quote Map
                  , :missing
                assert= source $ update-map-dynamic source :nil-value record
                assert= source $ update-map-dynamic source :false-value record
                assert= source $ update-map-dynamic source :zero-value record
                assert= source $ update-map-dynamic source :empty-value record
                assert= 5 @calls
                assert= 4 $ count source
                assert=
                  {} (|key false) (42 0)
                  update-map-dynamic
                    {} (|key false) (42 0)
                    , |key record
                assert=
                  {} (|key false) (42 0)
                  update-map-dynamic
                    {} (|key false) (42 0)
                    , 42 record
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map") (:name |rejects-string-target)
              :code $ quote $ update-map-dynamic |wrong :value
                fn (v)
                  fn-type $ Fn (Option Dynamic) (-> Dynamic) (:open :decode)
                  , v
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map") (:name |rejects-list-target)
              :code $ quote $ update-map-dynamic ([]) 0
                fn (v)
                  fn-type $ Fn (Option Dynamic) (-> Dynamic) (:open :decode)
                  , v
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:expect-trap "|[reel] expected map") (:name |rejects-struct-target)
              :code $ quote $ update-map-dynamic (reel.typed/Record :op 1 :id |record :time 0) :op
                fn (v)
                  fn-type $ Fn (Option Dynamic) (-> Dynamic) (:open :decode)
                  , v
              :tags $ #{} :migration :unit
            %{} 'TestEntry (:expect-trap |callback-failure) (:name |propagates-callback-failure)
              :code $ quote $ update-map-dynamic
                {} $ :zero-value 0
                , :zero-value
                  fn (value)
                    fn-type $ Fn (Option Dynamic) (-> Dynamic) (:open :decode)
                    raise |callback-failure
              :tags $ #{} :migration :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns reel.util $ :require (js-ffi.browser :as browser)
